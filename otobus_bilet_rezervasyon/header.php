<?php function aktif($f){ return basename($_SERVER['PHP_SELF'])==$f ? 'active' : ''; } ?>
<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <title>Otobüs Bileti Rezervasyon Sistemi</title>
    <link rel="stylesheet" href="assets/style.css?v=10">
</head>
<body>
<header class="topbar">
    <div class="topbar-inner">
        <div class="brand">Otobüs Bileti Rezervasyon</div>
        <nav>
            <a class="<?php echo aktif('index.php'); ?>" href="index.php">Ana Sayfa</a>
            <a class="<?php echo aktif('seferler.php'); ?>" href="seferler.php">Seferler</a>
            <a class="<?php echo aktif('rezervasyonlar.php'); ?>" href="rezervasyonlar.php">Rezervasyonlar</a>
            <a class="<?php echo aktif('biletler.php'); ?>" href="biletler.php">Biletler</a>
            <a class="<?php echo aktif('odemeler.php'); ?>" href="odemeler.php">Ödemeler</a>
        </nav>
    </div>
</header>
<main class="content">
