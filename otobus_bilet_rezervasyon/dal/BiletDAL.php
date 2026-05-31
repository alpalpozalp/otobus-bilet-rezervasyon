<?php
require_once __DIR__ . "/BaseDAL.php";
class BiletDAL extends BaseDAL {
    public function listele(){ return $this->listeleProc('sp_Bilet_Listele'); }

public function ekle($p){ return $this->calistirProc('sp_Bilet_Ekle', $p); }
public function guncelle($p){ return $this->calistirProc('sp_Bilet_Guncelle', $p); }
public function sil($id){ return $this->calistirProc('sp_Bilet_Sil', [$id]); }

}
?>
