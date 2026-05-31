<?php
require_once __DIR__ . "/business/SeferService.php";
require_once __DIR__ . "/business/LookupService.php";

$seferService = new SeferService();
$lookup = new LookupService();
$sehirler = $lookup->sehirler();
$mesaj = "";

$kalkis = isset($_GET['kalkis']) ? intval($_GET['kalkis']) : 0;
$varis = isset($_GET['varis']) ? intval($_GET['varis']) : 0;

try {
    if ($_SERVER['REQUEST_METHOD'] === 'POST' && $_POST['islem'] === 'sil') {
        $seferService->sil($_POST['sefer_id']);
        $mesaj = 'Sefer silindi.';
    }
} catch (Exception $e) {
    $mesaj = 'İşlem hatası: ' . $e->getMessage();
}

$seferler = ($kalkis || $varis) ? $seferService->ara($kalkis, $varis) : $seferService->listele();
include 'header.php';
?>
<h1>Sefer Ara ve Rezervasyon Yap</h1>
<?php if($mesaj) echo '<div class="message">'.htmlspecialchars($mesaj).'</div>'; ?>

<div class="panel">
    <h2>Güzergah Seç</h2>
    <p class="muted">Kalkış ve varış şehrini seçerek uygun seferleri listeleyebilirsin. Listede dolu ve boş koltuk sayıları da görünür.</p>
    <form method="get" class="form-grid">
        <label>Kalkış
            <select name="kalkis">
                <option value="0">Tümü</option>
                <?php foreach($sehirler as $s): ?>
                    <option value="<?=$s['sehir_id']?>" <?=$kalkis==$s['sehir_id']?'selected':''?>><?=htmlspecialchars($s['sehir_adi'])?></option>
                <?php endforeach; ?>
            </select>
        </label>
        <label>Varış
            <select name="varis">
                <option value="0">Tümü</option>
                <?php foreach($sehirler as $s): ?>
                    <option value="<?=$s['sehir_id']?>" <?=$varis==$s['sehir_id']?'selected':''?>><?=htmlspecialchars($s['sehir_adi'])?></option>
                <?php endforeach; ?>
            </select>
        </label>
        <button type="submit">Seferleri Göster</button>
        <a class="btn btn-light" href="seferler.php">Filtreyi Temizle</a>
    </form>
</div>

<div class="route-list">
<?php if(count($seferler)==0): ?>
    <div class="panel warn">Bu güzergah için kayıtlı sefer bulunamadı.</div>
<?php endif; ?>
<?php foreach($seferler as $s): ?>
    <div class="route-card">
        <div>
            <div class="route-title"><?=htmlspecialchars($s['kalkis_sehri'])?> → <?=htmlspecialchars($s['varis_sehri'])?></div>
            <div class="route-meta">
                <?=htmlspecialchars($s['plaka'])?> | <?=$s['kalkis_tarihi']?> | <?=$s['kalkis_saati']?> | <?=htmlspecialchars($s['tahmini_sure'])?> | <?=$s['fiyat']?> TL
            </div>
        </div>
        <div class="seat-box">
            <span class="pill">Toplam: <?=$s['toplam_koltuk']?></span>
            <span class="pill full">Dolu: <?=$s['dolu_koltuk']?></span>
            <span class="pill empty">Boş: <?=$s['bos_koltuk']?></span>
        </div>
        <div>
            <?php if($s['bos_koltuk'] > 0): ?>
                <a class="btn" href="rezervasyon_yap.php?sefer_id=<?=$s['sefer_id']?>">Rezervasyon Yap</a>
            <?php else: ?>
                <span class="pill full">Koltuk Yok</span>
            <?php endif; ?>
        </div>
    </div>
<?php endforeach; ?>
</div>

<?php include 'footer.php'; ?>
