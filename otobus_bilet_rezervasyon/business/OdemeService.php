<?php
require_once __DIR__ . "/../dal/OdemeDAL.php";
class OdemeService {
    private $dal;
    public function __construct(){ $this->dal = new OdemeDAL(); }
    public function listele(){ return $this->dal->listele(); }
    public function ekle($params){ return $this->dal->ekle($params); }
    public function guncelle($params){ return $this->dal->guncelle($params); }
    public function sil($id){ return $this->dal->sil($id); }
}
?>
