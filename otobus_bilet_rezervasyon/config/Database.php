<?php
class Database {
    private $host = "localhost";
    private $db_name = "otobus_bilet_db";
    private $username = "root";
    private $password = "";
    private $conn = null;
    public function baglan() {
        if ($this->conn != null) return $this->conn;
        try {
            $this->conn = new PDO("mysql:host={$this->host};dbname={$this->db_name};charset=utf8mb4", $this->username, $this->password);
            $this->conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
            $this->conn->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
            return $this->conn;
        } catch (PDOException $e) { die("Veritabanı bağlantı hatası: " . $e->getMessage()); }
    }
}
?>
