<?php
require_once __DIR__ . "/BaseDAL.php";
class RezervasyonDAL extends BaseDAL {
    public function listele(){ return $this->listeleProc('sp_Rezervasyon_Listele'); }
    public function hizliOlustur($p){ return $this->getirProc('sp_Rezervasyon_Bilet_Olustur', $p); }
    public function ekle($p){ return $this->calistirProc('sp_Rezervasyon_Ekle', $p); }
    public function guncelle($p){ return $this->calistirProc('sp_Rezervasyon_Guncelle', $p); }
    public function sil($id){ return $this->calistirProc('sp_Rezervasyon_Sil', [$id]); }
}
?>
