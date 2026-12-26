<?php

declare(strict_types=1);

// Appelé par create-project.sh sur le fichier privé du nouveau projet.
if (PHP_SAPI !== 'cli' || $argc !== 4) {
    exit(2);
}
[, $path, $profile, $configure] = $argv;
if ($profile !== 'api-jwt' && $configure !== 'yes') {
    exit(0);
}
$data = file_get_contents($path);
if ($data === false) {
    throw new RuntimeException('Lecture du fichier .env impossible.');
}
if ($profile === 'api-jwt') {
    $data = str_replace('JWT_SECRET=__JWT_SECRET__', 'JWT_SECRET=' . bin2hex(random_bytes(32)), $data, $count);
    if ($count !== 1) {
        throw new RuntimeException('Configuration JWT manquante ou dupliquée.');
    }
}
if ($configure === 'yes') {
    $password = stream_get_contents(STDIN);
    if ($password === false || strpbrk($password, "\r\n\0") !== false) {
        throw new RuntimeException('Le mot de passe doit tenir sur une ligne.');
    }
    // Guillemets doubles de phpdotenv avec interpolation désactivée pour les dollars.
    $quoted = '"' . addcslashes($password, "\\\"$") . '"';
    $data = preg_replace_callback(
        '/^DATABASE_PASSWORD=[^\r\n]*/m',
        static fn (): string => 'DATABASE_PASSWORD=' . $quoted,
        $data,
        -1,
        $count
    );
    if ($data === null || $count !== 1) {
        throw new RuntimeException('Configuration SQL manquante ou dupliquée.');
    }
}
if (file_put_contents($path, $data, LOCK_EX) !== strlen($data)) {
    throw new RuntimeException('Écriture du fichier .env impossible.');
}
