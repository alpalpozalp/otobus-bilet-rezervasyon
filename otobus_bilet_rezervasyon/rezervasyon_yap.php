<?php
require_once __DIR__ . "/business/SeferService.php";
require_once __DIR__ . "/business/LookupService.php";
require_once __DIR__ . "/business/RezervasyonService.php";

$seferService = new SeferService();
$lookup = new LookupService();
$rezService = new RezervasyonService();

$sefer_id = isset($_GET['sefer_id']) ? intval($_GET['sefer_id']) : (isset($_POST['sefer_id']) ? intval($_POST['sefer_id']) : 0);
$sefer = $seferService->detay($sefer_id);
$koltuklar = $sefer ? $lookup->bosKoltuklar($sefer_id) : [];
$mesaj = "";
$sonuc = null;

try {
    if ($_SERVER['REQUEST_METHOD'] === 'POST' && $sefer) {
        $sonuc = $rezService->hizliOlustur([
            trim($_POST['ad']),
            trim($_POST['soyad']),
            trim($_POST['email']),
            trim($_POST['telefon']),
            trim($_POST['tc_no']),
            $sefer_id,
            intval($_POST['koltuk_id']),
            $sefer['fiyat']
        ]);
        $mesaj = 'Rezervasyon ve bilet kaydı oluşturuldu.';
        $koltuklar = $lookup->bosKoltuklar($sefer_id);
    }
} catch (Exception $e) {
    $mesaj = 'İşlem hatası: ' . $e->getMessage();
}

include 'header.php';
?>
<h1>Rezervasyon Yap</h1>
<?php if($mesaj) echo '<div class="message">'.htmlspecialchars($mesaj).'</div>'; ?>

<?php if(!$sefer): ?>
    <div class="panel warn">Sefer bulunamadı. <a href="seferler.php">Seferlere dön</a></div>
<?php else: ?>
<div class="panel">
    <h2>Sefer Bilgisi</h2>
    <div class="detail">
        <div><b>Güzergah</b><br><?=htmlspecialchars($sefer['kalkis_sehri'])?> → <?=htmlspecialchars($sefer['varis_sehri'])?></div>
        <div><b>Tarih / Saat</b><br><?=$sefer['kalkis_tarihi']?> <?=$sefer['kalkis_saati']?></div>
        <div><b>Fiyat</b><br><?=$sefer['fiyat']?> TL</div>
        <div><b>Koltuk</b><br>Boş: <?=$sefer['bos_koltuk']?> / Dolu: <?=$sefer['dolu_koltuk']?></div>
    </div>
</div>

<div class="panel">
    <h2>Yolcu Bilgileri</h2>
    <p class="muted">Bu form doldurulunca sistem yolcu adına rezervasyon açar ve seçilen boş koltuk için bilet oluşturur.</p>
    <?php if(count($koltuklar)==0): ?>
        <div class="message warn">Bu seferde boş koltuk kalmamış.</div>
    <?php else: ?>
    <form method="post" class="form-grid two">
        <input type="hidden" name="sefer_id" value="<?=$sefer_id?>">
        <label>Ad<input name="ad" required placeholder="Ali"></label>
        <label>Soyad<input name="soyad" required placeholder="Yılmaz"></label>
        <label>E-posta<input type="email" name="email" required placeholder="ornek@mail.com"></label>
        <label>Telefon<input name="telefon" required placeholder="0555... "></label>
        <label>TC No<input name="tc_no" maxlength="11" required placeholder="11 haneli"></label>
        <label>Koltuk
            <select name="koltuk_id" required>
                <?php foreach($koltuklar as $k): ?>
                    <option value="<?=$k['koltuk_id']?>">Koltuk <?=$k['koltuk_no']?> - <?=htmlspecialchars($k['koltuk_tipi'])?></option>
                <?php endforeach; ?>
            </select>
        </label>
        <button type="submit">Rezervasyon Oluştur</button>
        <a class="btn btn-light" href="seferler.php">Seferlere Dön</a>
    </form>
    <?php endif; ?>
</div>
<?php if($sonuc && count($sonuc)): $r=$sonuc[0]; ?>
<div class="panel">
    <h2>Oluşturulan Kayıt</h2>
    <p>Rezervasyon No: <b>#<?=$r['rezervasyon_id']?></b> | Bilet No: <b><?=htmlspecialchars($r['bilet_no'])?></b></p>
    <a class="btn" href="odemeler.php">Ödeme Sayfasına Git</a>
</div>
<?php endif; ?>
<?php endif; ?>
<?php include 'footer.php'; ?>
