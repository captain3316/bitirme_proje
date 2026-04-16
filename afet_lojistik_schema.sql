-- ============================================================
-- AFET LOJISTIK - SIFIRDAN VERITABANI KURULUMU (MYSQL 8+)
-- Tablolar başlangıçta boştur, web işlemleri ile dolar.
-- ============================================================

CREATE DATABASE IF NOT EXISTS afet_lojistik
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_turkish_ci;

USE afet_lojistik;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS bildirimler;
DROP TABLE IF EXISTS stok_hareketleri;
DROP TABLE IF EXISTS tirlar;
DROP TABLE IF EXISTS stoklar;
DROP TABLE IF EXISTS merkezler;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- USERS
-- ============================================================
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ad VARCHAR(100) NOT NULL,
  soyad VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  telefon VARCHAR(20) NULL,
  tc_kimlik VARCHAR(11) NULL UNIQUE,
  adres TEXT NULL,
  hashed_password VARCHAR(255) NOT NULL,
  role ENUM('admin','toplama','dagitim') NOT NULL,
  aktif BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_users_role (role),
  INDEX idx_users_aktif (aktif)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

-- ============================================================
-- MERKEZLER
-- ============================================================
CREATE TABLE merkezler (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ad VARCHAR(200) NOT NULL,
  tip ENUM('toplama','dagitim') NOT NULL,
  il VARCHAR(100) NOT NULL,
  ilce VARCHAR(100) NOT NULL,
  mahalle VARCHAR(200) NULL,
  sokak VARCHAR(200) NULL,
  bina_no VARCHAR(20) NULL,
  tam_adres TEXT NULL,
  aktif BOOLEAN NOT NULL DEFAULT TRUE,
  yetkili_id INT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_merkez_yetkili
    FOREIGN KEY (yetkili_id) REFERENCES users(id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  INDEX idx_merkez_tip (tip),
  INDEX idx_merkez_aktif (aktif),
  INDEX idx_merkez_yetkili (yetkili_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

-- ============================================================
-- STOKLAR
-- ============================================================
CREATE TABLE stoklar (
  id INT AUTO_INCREMENT PRIMARY KEY,
  merkez_id INT NOT NULL,
  urun_adi VARCHAR(200) NOT NULL,
  marka VARCHAR(200) NULL,
  adet INT NOT NULL DEFAULT 0,
  gramaj FLOAT NULL,
  litre FLOAT NULL,
  birim VARCHAR(50) NOT NULL DEFAULT 'adet',
  kategori VARCHAR(100) NULL,
  son_guncelleme DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_stok_merkez
    FOREIGN KEY (merkez_id) REFERENCES merkezler(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  UNIQUE KEY uq_stok_merkez_urun_marka (merkez_id, urun_adi, marka),
  INDEX idx_stok_merkez (merkez_id),
  INDEX idx_stok_urun (urun_adi)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

-- ============================================================
-- TIRLAR
-- ============================================================
CREATE TABLE tirlar (
  id INT AUTO_INCREMENT PRIMARY KEY,
  plaka VARCHAR(20) NOT NULL,
  sofor_ad VARCHAR(200) NULL,
  sofor_telefon VARCHAR(20) NULL,
  kaynak_merkez_id INT NULL,
  hedef_merkez_id INT NOT NULL,
  durum ENUM('yolda','ulastu','tamamlandi') NOT NULL DEFAULT 'yolda',
  aciklama TEXT NULL,
  kayit_yapan_id INT NULL,
  ulasma_zamani DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_tir_kaynak_merkez
    FOREIGN KEY (kaynak_merkez_id) REFERENCES merkezler(id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_tir_hedef_merkez
    FOREIGN KEY (hedef_merkez_id) REFERENCES merkezler(id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_tir_kayit_yapan
    FOREIGN KEY (kayit_yapan_id) REFERENCES users(id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  INDEX idx_tir_hedef (hedef_merkez_id),
  INDEX idx_tir_durum (durum)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

-- ============================================================
-- STOK_HAREKETLERI
-- ============================================================
CREATE TABLE stok_hareketleri (
  id INT AUTO_INCREMENT PRIMARY KEY,
  stok_id INT NOT NULL,
  merkez_id INT NOT NULL,
  hareket_tip ENUM('giris','cikis','transfer') NOT NULL,
  miktar INT NOT NULL,
  onceki_miktar INT NULL,
  sonraki_miktar INT NULL,
  aciklama TEXT NULL,
  tir_id INT NULL,
  giris_yapan_id INT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_hareket_stok
    FOREIGN KEY (stok_id) REFERENCES stoklar(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_hareket_merkez
    FOREIGN KEY (merkez_id) REFERENCES merkezler(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_hareket_tir
    FOREIGN KEY (tir_id) REFERENCES tirlar(id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_hareket_user
    FOREIGN KEY (giris_yapan_id) REFERENCES users(id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  INDEX idx_hareket_stok (stok_id),
  INDEX idx_hareket_merkez (merkez_id),
  INDEX idx_hareket_tip (hareket_tip),
  INDEX idx_hareket_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

-- ============================================================
-- BILDIRIMLER
-- ============================================================
CREATE TABLE bildirimler (
  id INT AUTO_INCREMENT PRIMARY KEY,
  baslik VARCHAR(300) NOT NULL,
  icerik TEXT NOT NULL,
  tip VARCHAR(50) NOT NULL DEFAULT 'istek',
  kaynak_merkez_id INT NULL,
  gonderen_id INT NULL,
  alici_id INT NULL,
  okundu BOOLEAN NOT NULL DEFAULT FALSE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_bildirim_kaynak_merkez
    FOREIGN KEY (kaynak_merkez_id) REFERENCES merkezler(id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_bildirim_gonderen
    FOREIGN KEY (gonderen_id) REFERENCES users(id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_bildirim_alici
    FOREIGN KEY (alici_id) REFERENCES users(id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  INDEX idx_bildirim_alici (alici_id),
  INDEX idx_bildirim_okundu (okundu),
  INDEX idx_bildirim_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

-- ============================================================
-- TRIGGERLAR
-- ============================================================
DELIMITER $$

DROP TRIGGER IF EXISTS trg_stok_hareketi_after_insert $$
CREATE TRIGGER trg_stok_hareketi_after_insert
AFTER INSERT ON stok_hareketleri
FOR EACH ROW
BEGIN
  IF NEW.hareket_tip = 'giris' THEN
    UPDATE stoklar
    SET adet = adet + NEW.miktar,
        son_guncelleme = NOW()
    WHERE id = NEW.stok_id;
  ELSEIF NEW.hareket_tip = 'cikis' THEN
    UPDATE stoklar
    SET adet = GREATEST(0, adet - NEW.miktar),
        son_guncelleme = NOW()
    WHERE id = NEW.stok_id;
  END IF;
END $$

DROP TRIGGER IF EXISTS trg_tir_durum_ulasti_bildirim $$
CREATE TRIGGER trg_tir_durum_ulasti_bildirim
AFTER UPDATE ON tirlar
FOR EACH ROW
BEGIN
  DECLARE v_yetkili_id INT;
  DECLARE v_merkez_ad VARCHAR(200);

  IF NEW.durum = 'ulastu' AND OLD.durum <> 'ulastu' THEN
    SELECT m.yetkili_id, m.ad
      INTO v_yetkili_id, v_merkez_ad
    FROM merkezler m
    WHERE m.id = NEW.hedef_merkez_id
      AND m.aktif = TRUE
    LIMIT 1;

    IF v_yetkili_id IS NOT NULL THEN
      INSERT INTO bildirimler (
        baslik, icerik, tip, kaynak_merkez_id, gonderen_id, alici_id, okundu, created_at
      ) VALUES (
        'Tır Ulaştı',
        CONCAT(NEW.plaka, ' plakalı tır "', v_merkez_ad, '" merkezine ulaştı.'),
        'bilgi',
        NEW.hedef_merkez_id,
        NEW.kayit_yapan_id,
        v_yetkili_id,
        FALSE,
        NOW()
      );
    END IF;
  END IF;
END $$

DROP TRIGGER IF EXISTS trg_stok_kritik_bildirim $$
CREATE TRIGGER trg_stok_kritik_bildirim
AFTER UPDATE ON stoklar
FOR EACH ROW
BEGIN
  DECLARE v_yetkili_id INT;

  IF NEW.adet <= 10 AND OLD.adet > 10 THEN
    SELECT m.yetkili_id
      INTO v_yetkili_id
    FROM merkezler m
    WHERE m.id = NEW.merkez_id
      AND m.aktif = TRUE
    LIMIT 1;

    IF v_yetkili_id IS NOT NULL THEN
      INSERT INTO bildirimler (
        baslik, icerik, tip, kaynak_merkez_id, alici_id, okundu, created_at
      ) VALUES (
        'Kritik Stok Uyarısı',
        CONCAT('"', NEW.urun_adi, '" ürününün stoğu kritik seviyeye düştü. Kalan: ', NEW.adet),
        'uyari',
        NEW.merkez_id,
        v_yetkili_id,
        FALSE,
        NOW()
      );
    END IF;
  END IF;
END $$

DELIMITER ;

-- ============================================================
-- NOT: Bu dosya örnek veri INSERT etmez.
-- Tablolar bilinçli olarak boş bırakılır.
-- ============================================================
