DROP DATABASE IF EXISTS otobus_bilet_db;
CREATE DATABASE otobus_bilet_db CHARACTER SET utf8mb4 COLLATE utf8mb4_turkish_ci;
USE otobus_bilet_db;

CREATE TABLE Kullanicilar (
    kullanici_id INT AUTO_INCREMENT PRIMARY KEY,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    telefon VARCHAR(20) NOT NULL UNIQUE,
    sifre VARCHAR(100) NOT NULL,
    rol VARCHAR(20) NOT NULL DEFAULT 'Musteri',
    kayit_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    aktif_mi TINYINT(1) NOT NULL DEFAULT 1,
    CHECK (rol IN ('Musteri','Admin'))
);

CREATE TABLE Yolcular (
    yolcu_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT NOT NULL,
    tc_no VARCHAR(11) NOT NULL UNIQUE,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    telefon VARCHAR(20) NULL,
    dogum_tarihi DATE NULL,
    FOREIGN KEY (kullanici_id) REFERENCES Kullanicilar(kullanici_id)
);

CREATE TABLE Sehirler (
    sehir_id INT AUTO_INCREMENT PRIMARY KEY,
    sehir_adi VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Otobusler (
    otobus_id INT AUTO_INCREMENT PRIMARY KEY,
    plaka VARCHAR(15) NOT NULL UNIQUE,
    marka VARCHAR(50) NOT NULL,
    model VARCHAR(50) NULL,
    koltuk_sayisi INT NOT NULL,
    aktif_mi TINYINT(1) NOT NULL DEFAULT 1,
    CHECK (koltuk_sayisi > 0)
);

CREATE TABLE Koltuklar (
    koltuk_id INT AUTO_INCREMENT PRIMARY KEY,
    otobus_id INT NOT NULL,
    koltuk_no INT NOT NULL,
    koltuk_tipi VARCHAR(20) NOT NULL,
    FOREIGN KEY (otobus_id) REFERENCES Otobusler(otobus_id),
    UNIQUE (otobus_id, koltuk_no),
    CHECK (koltuk_tipi IN ('Tekli','Ciftli'))
);

CREATE TABLE Seferler (
    sefer_id INT AUTO_INCREMENT PRIMARY KEY,
    otobus_id INT NOT NULL,
    kalkis_sehir_id INT NOT NULL,
    varis_sehir_id INT NOT NULL,
    kalkis_tarihi DATE NOT NULL,
    kalkis_saati TIME NOT NULL,
    tahmini_sure VARCHAR(30) NOT NULL,
    fiyat DECIMAL(10,2) NOT NULL,
    durum VARCHAR(20) NOT NULL DEFAULT 'Planlandi',
    FOREIGN KEY (otobus_id) REFERENCES Otobusler(otobus_id),
    FOREIGN KEY (kalkis_sehir_id) REFERENCES Sehirler(sehir_id),
    FOREIGN KEY (varis_sehir_id) REFERENCES Sehirler(sehir_id),
    CHECK (fiyat > 0),
    CHECK (kalkis_sehir_id <> varis_sehir_id),
    CHECK (durum IN ('Planlandi','Tamamlandi','Iptal'))
);

CREATE TABLE Rezervasyonlar (
    rezervasyon_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT NOT NULL,
    rezervasyon_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    toplam_tutar DECIMAL(10,2) NOT NULL DEFAULT 0,
    durum VARCHAR(20) NOT NULL DEFAULT 'Beklemede',
    FOREIGN KEY (kullanici_id) REFERENCES Kullanicilar(kullanici_id),
    CHECK (toplam_tutar >= 0),
    CHECK (durum IN ('Beklemede','Onaylandi','Iptal'))
);

CREATE TABLE Biletler (
    bilet_id INT AUTO_INCREMENT PRIMARY KEY,
    rezervasyon_id INT NOT NULL,
    sefer_id INT NOT NULL,
    yolcu_id INT NOT NULL,
    koltuk_id INT NOT NULL,
    bilet_no VARCHAR(30) NOT NULL UNIQUE,
    bilet_fiyati DECIMAL(10,2) NOT NULL,
    durum VARCHAR(20) NOT NULL DEFAULT 'Aktif',
    FOREIGN KEY (rezervasyon_id) REFERENCES Rezervasyonlar(rezervasyon_id) ON DELETE CASCADE,
    FOREIGN KEY (sefer_id) REFERENCES Seferler(sefer_id),
    FOREIGN KEY (yolcu_id) REFERENCES Yolcular(yolcu_id),
    FOREIGN KEY (koltuk_id) REFERENCES Koltuklar(koltuk_id),
    UNIQUE (sefer_id, koltuk_id),
    CHECK (bilet_fiyati > 0),
    CHECK (durum IN ('Aktif','Iptal'))
);

CREATE TABLE Odemeler (
    odeme_id INT AUTO_INCREMENT PRIMARY KEY,
    rezervasyon_id INT NOT NULL UNIQUE,
    odeme_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    odeme_tutari DECIMAL(10,2) NOT NULL,
    odeme_tipi VARCHAR(30) NOT NULL,
    odeme_durumu VARCHAR(20) NOT NULL DEFAULT 'Basarili',
    FOREIGN KEY (rezervasyon_id) REFERENCES Rezervasyonlar(rezervasyon_id) ON DELETE CASCADE,
    CHECK (odeme_tutari > 0),
    CHECK (odeme_tipi IN ('Kredi Karti','Nakit','Havale')),
    CHECK (odeme_durumu IN ('Basarili','Basarisiz','Iade'))
);

DELIMITER $$

CREATE FUNCTION fn_RezervasyonToplam(p_rezervasyon_id INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_toplam DECIMAL(10,2);
    SELECT IFNULL(SUM(bilet_fiyati), 0) INTO v_toplam
    FROM Biletler
    WHERE rezervasyon_id = p_rezervasyon_id AND durum = 'Aktif';
    RETURN v_toplam;
END$$

CREATE FUNCTION fn_BosKoltukSayisi(p_sefer_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_toplam INT;
    DECLARE v_dolu INT;
    SELECT o.koltuk_sayisi INTO v_toplam
    FROM Seferler s INNER JOIN Otobusler o ON s.otobus_id = o.otobus_id
    WHERE s.sefer_id = p_sefer_id;
    SELECT COUNT(*) INTO v_dolu FROM Biletler WHERE sefer_id = p_sefer_id AND durum = 'Aktif';
    RETURN IFNULL(v_toplam, 0) - IFNULL(v_dolu, 0);
END$$

CREATE FUNCTION fn_DoluKoltukSayisi(p_sefer_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_dolu INT;
    SELECT COUNT(*) INTO v_dolu
    FROM Biletler
    WHERE sefer_id = p_sefer_id AND durum = 'Aktif';
    RETURN IFNULL(v_dolu, 0);
END$$

CREATE TRIGGER trg_bilet_eklendi_toplam_guncelle
AFTER INSERT ON Biletler
FOR EACH ROW
BEGIN
    UPDATE Rezervasyonlar SET toplam_tutar = fn_RezervasyonToplam(NEW.rezervasyon_id)
    WHERE rezervasyon_id = NEW.rezervasyon_id;
END$$

CREATE TRIGGER trg_bilet_silindi_toplam_guncelle
AFTER DELETE ON Biletler
FOR EACH ROW
BEGIN
    UPDATE Rezervasyonlar SET toplam_tutar = fn_RezervasyonToplam(OLD.rezervasyon_id)
    WHERE rezervasyon_id = OLD.rezervasyon_id;
END$$

CREATE TRIGGER trg_odeme_basarili_rezervasyon_onayla
AFTER INSERT ON Odemeler
FOR EACH ROW
BEGIN
    IF NEW.odeme_durumu = 'Basarili' THEN
        UPDATE Rezervasyonlar SET durum = 'Onaylandi'
        WHERE rezervasyon_id = NEW.rezervasyon_id;
    END IF;
END$$

CREATE TRIGGER trg_odeme_guncellendi_rezervasyon_onayla
AFTER UPDATE ON Odemeler
FOR EACH ROW
BEGIN
    IF NEW.odeme_durumu = 'Basarili' THEN
        UPDATE Rezervasyonlar SET durum = 'Onaylandi'
        WHERE rezervasyon_id = NEW.rezervasyon_id;
    END IF;
END$$

CREATE PROCEDURE sp_Kullanici_Ekle(IN p_ad VARCHAR(50), IN p_soyad VARCHAR(50), IN p_email VARCHAR(100), IN p_telefon VARCHAR(20), IN p_sifre VARCHAR(100), IN p_rol VARCHAR(20))
BEGIN INSERT INTO Kullanicilar(ad,soyad,email,telefon,sifre,rol) VALUES(p_ad,p_soyad,p_email,p_telefon,p_sifre,p_rol); END$$
CREATE PROCEDURE sp_Kullanici_Guncelle(IN p_id INT, IN p_ad VARCHAR(50), IN p_soyad VARCHAR(50), IN p_email VARCHAR(100), IN p_telefon VARCHAR(20), IN p_sifre VARCHAR(100), IN p_rol VARCHAR(20), IN p_aktif TINYINT)
BEGIN UPDATE Kullanicilar SET ad=p_ad,soyad=p_soyad,email=p_email,telefon=p_telefon,sifre=p_sifre,rol=p_rol,aktif_mi=p_aktif WHERE kullanici_id=p_id; END$$
CREATE PROCEDURE sp_Kullanici_Sil(IN p_id INT) BEGIN DELETE FROM Kullanicilar WHERE kullanici_id=p_id; END$$
CREATE PROCEDURE sp_Kullanici_Listele() BEGIN SELECT kullanici_id,ad,soyad,email,telefon,rol,kayit_tarihi,aktif_mi FROM Kullanicilar ORDER BY kullanici_id; END$$

CREATE PROCEDURE sp_Yolcu_Ekle(IN p_kullanici_id INT, IN p_tc_no VARCHAR(11), IN p_ad VARCHAR(50), IN p_soyad VARCHAR(50), IN p_telefon VARCHAR(20), IN p_dogum DATE)
BEGIN INSERT INTO Yolcular(kullanici_id,tc_no,ad,soyad,telefon,dogum_tarihi) VALUES(p_kullanici_id,p_tc_no,p_ad,p_soyad,p_telefon,p_dogum); END$$
CREATE PROCEDURE sp_Yolcu_Guncelle(IN p_id INT, IN p_kullanici_id INT, IN p_tc_no VARCHAR(11), IN p_ad VARCHAR(50), IN p_soyad VARCHAR(50), IN p_telefon VARCHAR(20), IN p_dogum DATE)
BEGIN UPDATE Yolcular SET kullanici_id=p_kullanici_id,tc_no=p_tc_no,ad=p_ad,soyad=p_soyad,telefon=p_telefon,dogum_tarihi=p_dogum WHERE yolcu_id=p_id; END$$
CREATE PROCEDURE sp_Yolcu_Sil(IN p_id INT) BEGIN DELETE FROM Yolcular WHERE yolcu_id=p_id; END$$
CREATE PROCEDURE sp_Yolcu_Listele() BEGIN SELECT y.*, CONCAT(k.ad,' ',k.soyad) AS kullanici FROM Yolcular y INNER JOIN Kullanicilar k ON y.kullanici_id=k.kullanici_id ORDER BY y.yolcu_id; END$$

CREATE PROCEDURE sp_Sehir_Ekle(IN p_ad VARCHAR(50)) BEGIN INSERT INTO Sehirler(sehir_adi) VALUES(p_ad); END$$
CREATE PROCEDURE sp_Sehir_Guncelle(IN p_id INT, IN p_ad VARCHAR(50)) BEGIN UPDATE Sehirler SET sehir_adi=p_ad WHERE sehir_id=p_id; END$$
CREATE PROCEDURE sp_Sehir_Sil(IN p_id INT) BEGIN DELETE FROM Sehirler WHERE sehir_id=p_id; END$$
CREATE PROCEDURE sp_Sehir_Listele() BEGIN SELECT * FROM Sehirler ORDER BY sehir_adi; END$$

CREATE PROCEDURE sp_Otobus_Ekle(IN p_plaka VARCHAR(15), IN p_marka VARCHAR(50), IN p_model VARCHAR(50), IN p_koltuk INT)
BEGIN INSERT INTO Otobusler(plaka,marka,model,koltuk_sayisi) VALUES(p_plaka,p_marka,p_model,p_koltuk); END$$
CREATE PROCEDURE sp_Otobus_Guncelle(IN p_id INT, IN p_plaka VARCHAR(15), IN p_marka VARCHAR(50), IN p_model VARCHAR(50), IN p_koltuk INT, IN p_aktif TINYINT)
BEGIN UPDATE Otobusler SET plaka=p_plaka,marka=p_marka,model=p_model,koltuk_sayisi=p_koltuk,aktif_mi=p_aktif WHERE otobus_id=p_id; END$$
CREATE PROCEDURE sp_Otobus_Sil(IN p_id INT) BEGIN DELETE FROM Otobusler WHERE otobus_id=p_id; END$$
CREATE PROCEDURE sp_Otobus_Listele() BEGIN SELECT * FROM Otobusler ORDER BY otobus_id; END$$

CREATE PROCEDURE sp_Koltuk_Ekle(IN p_otobus_id INT, IN p_no INT, IN p_tip VARCHAR(20)) BEGIN INSERT INTO Koltuklar(otobus_id,koltuk_no,koltuk_tipi) VALUES(p_otobus_id,p_no,p_tip); END$$
CREATE PROCEDURE sp_Koltuk_Guncelle(IN p_id INT, IN p_otobus_id INT, IN p_no INT, IN p_tip VARCHAR(20)) BEGIN UPDATE Koltuklar SET otobus_id=p_otobus_id,koltuk_no=p_no,koltuk_tipi=p_tip WHERE koltuk_id=p_id; END$$
CREATE PROCEDURE sp_Koltuk_Sil(IN p_id INT) BEGIN DELETE FROM Koltuklar WHERE koltuk_id=p_id; END$$
CREATE PROCEDURE sp_Koltuk_Listele() BEGIN SELECT k.*, o.plaka FROM Koltuklar k INNER JOIN Otobusler o ON k.otobus_id=o.otobus_id ORDER BY o.plaka,k.koltuk_no; END$$

CREATE PROCEDURE sp_Sefer_Ekle(IN p_otobus_id INT, IN p_kalkis INT, IN p_varis INT, IN p_tarih DATE, IN p_saat TIME, IN p_sure VARCHAR(30), IN p_fiyat DECIMAL(10,2))
BEGIN INSERT INTO Seferler(otobus_id,kalkis_sehir_id,varis_sehir_id,kalkis_tarihi,kalkis_saati,tahmini_sure,fiyat) VALUES(p_otobus_id,p_kalkis,p_varis,p_tarih,p_saat,p_sure,p_fiyat); END$$
CREATE PROCEDURE sp_Sefer_Guncelle(IN p_id INT, IN p_otobus_id INT, IN p_kalkis INT, IN p_varis INT, IN p_tarih DATE, IN p_saat TIME, IN p_sure VARCHAR(30), IN p_fiyat DECIMAL(10,2), IN p_durum VARCHAR(20))
BEGIN UPDATE Seferler SET otobus_id=p_otobus_id,kalkis_sehir_id=p_kalkis,varis_sehir_id=p_varis,kalkis_tarihi=p_tarih,kalkis_saati=p_saat,tahmini_sure=p_sure,fiyat=p_fiyat,durum=p_durum WHERE sefer_id=p_id; END$$
CREATE PROCEDURE sp_Sefer_Sil(IN p_id INT) BEGIN DELETE FROM Seferler WHERE sefer_id=p_id; END$$
CREATE PROCEDURE sp_Sefer_Listele()
BEGIN
    SELECT s.sefer_id,s.otobus_id,o.plaka,o.koltuk_sayisi AS toplam_koltuk,
           s.kalkis_sehir_id,ks.sehir_adi AS kalkis_sehri,
           s.varis_sehir_id,vs.sehir_adi AS varis_sehri,
           s.kalkis_tarihi,s.kalkis_saati,s.tahmini_sure,s.fiyat,s.durum,
           fn_DoluKoltukSayisi(s.sefer_id) AS dolu_koltuk,
           fn_BosKoltukSayisi(s.sefer_id) AS bos_koltuk
    FROM Seferler s
    INNER JOIN Otobusler o ON s.otobus_id=o.otobus_id
    INNER JOIN Sehirler ks ON s.kalkis_sehir_id=ks.sehir_id
    INNER JOIN Sehirler vs ON s.varis_sehir_id=vs.sehir_id
    ORDER BY s.kalkis_tarihi,s.kalkis_saati;
END$$

CREATE PROCEDURE sp_Sefer_Ara(IN p_kalkis INT, IN p_varis INT)
BEGIN
    SELECT s.sefer_id,s.otobus_id,o.plaka,o.koltuk_sayisi AS toplam_koltuk,
           s.kalkis_sehir_id,ks.sehir_adi AS kalkis_sehri,
           s.varis_sehir_id,vs.sehir_adi AS varis_sehri,
           s.kalkis_tarihi,s.kalkis_saati,s.tahmini_sure,s.fiyat,s.durum,
           fn_DoluKoltukSayisi(s.sefer_id) AS dolu_koltuk,
           fn_BosKoltukSayisi(s.sefer_id) AS bos_koltuk
    FROM Seferler s
    INNER JOIN Otobusler o ON s.otobus_id=o.otobus_id
    INNER JOIN Sehirler ks ON s.kalkis_sehir_id=ks.sehir_id
    INNER JOIN Sehirler vs ON s.varis_sehir_id=vs.sehir_id
    WHERE (p_kalkis = 0 OR s.kalkis_sehir_id = p_kalkis)
      AND (p_varis = 0 OR s.varis_sehir_id = p_varis)
    ORDER BY s.kalkis_tarihi,s.kalkis_saati;
END$$

CREATE PROCEDURE sp_Sefer_Detay(IN p_sefer_id INT)
BEGIN
    SELECT s.sefer_id,s.otobus_id,o.plaka,o.koltuk_sayisi AS toplam_koltuk,
           ks.sehir_adi AS kalkis_sehri, vs.sehir_adi AS varis_sehri,
           s.kalkis_tarihi,s.kalkis_saati,s.tahmini_sure,s.fiyat,s.durum,
           fn_DoluKoltukSayisi(s.sefer_id) AS dolu_koltuk,
           fn_BosKoltukSayisi(s.sefer_id) AS bos_koltuk
    FROM Seferler s
    INNER JOIN Otobusler o ON s.otobus_id=o.otobus_id
    INNER JOIN Sehirler ks ON s.kalkis_sehir_id=ks.sehir_id
    INNER JOIN Sehirler vs ON s.varis_sehir_id=vs.sehir_id
    WHERE s.sefer_id = p_sefer_id;
END$$

CREATE PROCEDURE sp_Bos_Koltuk_Listele(IN p_sefer_id INT)
BEGIN
    SELECT k.koltuk_id, k.koltuk_no, k.koltuk_tipi
    FROM Koltuklar k
    INNER JOIN Seferler s ON k.otobus_id = s.otobus_id
    WHERE s.sefer_id = p_sefer_id
      AND k.koltuk_id NOT IN (
          SELECT b.koltuk_id FROM Biletler b
          WHERE b.sefer_id = p_sefer_id AND b.durum = 'Aktif'
      )
    ORDER BY k.koltuk_no;
END$$

CREATE PROCEDURE sp_Rezervasyon_Ekle(IN p_kullanici_id INT) BEGIN INSERT INTO Rezervasyonlar(kullanici_id) VALUES(p_kullanici_id); END$$
CREATE PROCEDURE sp_Rezervasyon_Guncelle(IN p_id INT, IN p_kullanici_id INT, IN p_toplam DECIMAL(10,2), IN p_durum VARCHAR(20)) BEGIN UPDATE Rezervasyonlar SET kullanici_id=p_kullanici_id,toplam_tutar=p_toplam,durum=p_durum WHERE rezervasyon_id=p_id; END$$
CREATE PROCEDURE sp_Rezervasyon_Sil(IN p_id INT) BEGIN DELETE FROM Rezervasyonlar WHERE rezervasyon_id=p_id; END$$
CREATE PROCEDURE sp_Rezervasyon_Listele() BEGIN SELECT r.*, CONCAT(k.ad,' ',k.soyad) AS kullanici FROM Rezervasyonlar r INNER JOIN Kullanicilar k ON r.kullanici_id=k.kullanici_id ORDER BY r.rezervasyon_id DESC; END$$

CREATE PROCEDURE sp_Rezervasyon_Bilet_Olustur(
    IN p_ad VARCHAR(50), IN p_soyad VARCHAR(50), IN p_email VARCHAR(100), IN p_telefon VARCHAR(20), IN p_tc_no VARCHAR(11),
    IN p_sefer_id INT, IN p_koltuk_id INT, IN p_fiyat DECIMAL(10,2)
)
BEGIN
    DECLARE v_kullanici_id INT DEFAULT 0;
    DECLARE v_yolcu_id INT DEFAULT 0;
    DECLARE v_rezervasyon_id INT DEFAULT 0;
    DECLARE v_bilet_no VARCHAR(30);

    SELECT IFNULL((SELECT kullanici_id FROM Kullanicilar WHERE email = p_email LIMIT 1),0) INTO v_kullanici_id;
    IF v_kullanici_id = 0 THEN
        INSERT INTO Kullanicilar(ad,soyad,email,telefon,sifre,rol)
        VALUES(p_ad,p_soyad,p_email,p_telefon,'123456','Musteri');
        SET v_kullanici_id = LAST_INSERT_ID();
    END IF;

    SELECT IFNULL((SELECT yolcu_id FROM Yolcular WHERE tc_no = p_tc_no LIMIT 1),0) INTO v_yolcu_id;
    IF v_yolcu_id = 0 THEN
        INSERT INTO Yolcular(kullanici_id,tc_no,ad,soyad,telefon,dogum_tarihi)
        VALUES(v_kullanici_id,p_tc_no,p_ad,p_soyad,p_telefon,NULL);
        SET v_yolcu_id = LAST_INSERT_ID();
    END IF;

    INSERT INTO Rezervasyonlar(kullanici_id) VALUES(v_kullanici_id);
    SET v_rezervasyon_id = LAST_INSERT_ID();
    SET v_bilet_no = CONCAT('BLT',DATE_FORMAT(NOW(),'%Y%m%d%H%i%s'),FLOOR(RAND()*1000));

    INSERT INTO Biletler(rezervasyon_id,sefer_id,yolcu_id,koltuk_id,bilet_no,bilet_fiyati)
    VALUES(v_rezervasyon_id,p_sefer_id,v_yolcu_id,p_koltuk_id,v_bilet_no,p_fiyat);

    SELECT v_rezervasyon_id AS rezervasyon_id, v_bilet_no AS bilet_no;
END$$

CREATE PROCEDURE sp_Bilet_Ekle(IN p_rezervasyon_id INT, IN p_sefer_id INT, IN p_yolcu_id INT, IN p_koltuk_id INT, IN p_fiyat DECIMAL(10,2))
BEGIN INSERT INTO Biletler(rezervasyon_id,sefer_id,yolcu_id,koltuk_id,bilet_no,bilet_fiyati) VALUES(p_rezervasyon_id,p_sefer_id,p_yolcu_id,p_koltuk_id,CONCAT('BLT',DATE_FORMAT(NOW(),'%Y%m%d%H%i%s'),FLOOR(RAND()*1000)),p_fiyat); END$$
CREATE PROCEDURE sp_Bilet_Guncelle(IN p_id INT, IN p_rezervasyon_id INT, IN p_sefer_id INT, IN p_yolcu_id INT, IN p_koltuk_id INT, IN p_fiyat DECIMAL(10,2), IN p_durum VARCHAR(20))
BEGIN UPDATE Biletler SET rezervasyon_id=p_rezervasyon_id,sefer_id=p_sefer_id,yolcu_id=p_yolcu_id,koltuk_id=p_koltuk_id,bilet_fiyati=p_fiyat,durum=p_durum WHERE bilet_id=p_id; UPDATE Rezervasyonlar SET toplam_tutar=fn_RezervasyonToplam(p_rezervasyon_id) WHERE rezervasyon_id=p_rezervasyon_id; END$$
CREATE PROCEDURE sp_Bilet_Sil(IN p_id INT) BEGIN DELETE FROM Biletler WHERE bilet_id=p_id; END$$
CREATE PROCEDURE sp_Bilet_Listele()
BEGIN SELECT b.*, CONCAT(y.ad,' ',y.soyad) AS yolcu, k.koltuk_no, ks.sehir_adi AS kalkis_sehri, vs.sehir_adi AS varis_sehri FROM Biletler b INNER JOIN Yolcular y ON b.yolcu_id=y.yolcu_id INNER JOIN Koltuklar k ON b.koltuk_id=k.koltuk_id INNER JOIN Seferler s ON b.sefer_id=s.sefer_id INNER JOIN Sehirler ks ON s.kalkis_sehir_id=ks.sehir_id INNER JOIN Sehirler vs ON s.varis_sehir_id=vs.sehir_id ORDER BY b.bilet_id DESC; END$$

CREATE PROCEDURE sp_Odeme_Ekle(IN p_rezervasyon_id INT, IN p_tutar DECIMAL(10,2), IN p_tip VARCHAR(30), IN p_durum VARCHAR(20)) BEGIN INSERT INTO Odemeler(rezervasyon_id,odeme_tutari,odeme_tipi,odeme_durumu) VALUES(p_rezervasyon_id,p_tutar,p_tip,p_durum); END$$
CREATE PROCEDURE sp_Odeme_Guncelle(IN p_id INT, IN p_rezervasyon_id INT, IN p_tutar DECIMAL(10,2), IN p_tip VARCHAR(30), IN p_durum VARCHAR(20)) BEGIN UPDATE Odemeler SET rezervasyon_id=p_rezervasyon_id,odeme_tutari=p_tutar,odeme_tipi=p_tip,odeme_durumu=p_durum WHERE odeme_id=p_id; END$$
CREATE PROCEDURE sp_Odeme_Sil(IN p_id INT) BEGIN DELETE FROM Odemeler WHERE odeme_id=p_id; END$$
CREATE PROCEDURE sp_Odeme_Listele() BEGIN SELECT * FROM Odemeler ORDER BY odeme_id DESC; END$$

DELIMITER ;

INSERT INTO Kullanicilar(ad,soyad,email,telefon,sifre,rol) VALUES
('Ali','Yilmaz','ali@example.com','05550000001','123456','Musteri'),
('Ayse','Demir','ayse@example.com','05550000002','123456','Musteri'),
('Admin','Kullanici','admin@example.com','05550000003','123456','Admin');
INSERT INTO Yolcular(kullanici_id,tc_no,ad,soyad,telefon,dogum_tarihi) VALUES
(1,'11111111111','Ali','Yilmaz','05550000001','2000-05-10'),
(2,'22222222222','Ayse','Demir','05550000002','2001-07-12'),
(1,'33333333333','Mehmet','Yilmaz','05550000004','1998-03-15');
INSERT INTO Sehirler(sehir_adi) VALUES ('Istanbul'),('Ankara'),('Izmir'),('Bursa'),('Antalya');
INSERT INTO Otobusler(plaka,marka,model,koltuk_sayisi) VALUES ('34 ABC 123','Mercedes','Travego',10),('06 DEF 456','MAN','Lion Coach',10);
INSERT INTO Koltuklar(otobus_id,koltuk_no,koltuk_tipi) VALUES
(1,1,'Tekli'),(1,2,'Ciftli'),(1,3,'Ciftli'),(1,4,'Tekli'),(1,5,'Ciftli'),(1,6,'Ciftli'),(1,7,'Tekli'),(1,8,'Ciftli'),(1,9,'Ciftli'),(1,10,'Tekli'),
(2,1,'Tekli'),(2,2,'Ciftli'),(2,3,'Ciftli'),(2,4,'Tekli'),(2,5,'Ciftli'),(2,6,'Ciftli'),(2,7,'Tekli'),(2,8,'Ciftli'),(2,9,'Ciftli'),(2,10,'Tekli');
INSERT INTO Seferler(otobus_id,kalkis_sehir_id,varis_sehir_id,kalkis_tarihi,kalkis_saati,tahmini_sure,fiyat) VALUES
(1,1,2,'2026-06-15','09:30:00','5 saat',650.00),
(2,2,3,'2026-06-16','11:00:00','7 saat',800.00);
CALL sp_Rezervasyon_Ekle(1);
CALL sp_Bilet_Ekle(1,1,1,1,650.00);
CALL sp_Odeme_Ekle(1,650.00,'Kredi Karti','Basarili');
