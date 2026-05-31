<?php
require_once __DIR__ . "/BaseDAL.php";
class OdemeDAL extends BaseDAL {
    public function listele(){ return $this->listeleProc('sp_Odeme_Listele'); }

public function ekle($p){ return $this->calistirProc('sp_Odeme_Ekle', $p); }
public function guncelle($p){ return $this->calistirProc('sp_Odeme_Guncelle', $p); }
public function sil($id){ return $this->calistirProc('sp_Odeme_Sil', [$id]); }

}
?>
