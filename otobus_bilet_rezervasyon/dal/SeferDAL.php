<?php
require_once __DIR__ . "/BaseDAL.php";
class SeferDAL extends BaseDAL {
    public function listele(){ return $this->listeleProc('sp_Sefer_Listele'); }
    public function ara($kalkis, $varis){ return $this->getirProc('sp_Sefer_Ara', [$kalkis, $varis]); }
    public function detay($id){ $r = $this->getirProc('sp_Sefer_Detay', [$id]); return count($r) ? $r[0] : null; }
    public function ekle($p){ return $this->calistirProc('sp_Sefer_Ekle', $p); }
    public function guncelle($p){ return $this->calistirProc('sp_Sefer_Guncelle', $p); }
    public function sil($id){ return $this->calistirProc('sp_Sefer_Sil', [$id]); }
}
?>
