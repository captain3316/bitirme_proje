# Afet Lojistik Yönetim Sistemi

Doğal afetler sırasında lojistik ve yardım dağıtımını yönetmek için geliştirilmiş Full Stack web uygulaması.

## 📋 Özellikler

### 👥 Rol Bazlı Erişim
- **Admin**: Sistem yönetimi, kullanıcı ve merkez yönetimi
- **Toplama Yetkili**: Stok toplama, tır oluşturma ve gönderme
- **Dağıtım Yetkili**: Gelen tırları yönetme, stok dağıtım

### 📦 Stok Yönetimi
- Merkezlere göre stok takibi
- Stok girişi ve çıkışı kaydı
- Otomatik stok hareketleri

### 🚛 Tır Yönetimi
- Tır oluşturma ve stok yükleme
- Tır durumu takibi (Yolda, Ulaştı, Tamamlandı)
- Dağıtım merkezi dinamik seçimi

### 📊 Raporlama
- Tamamlanan dağıtımlar
- Hareket geçmişi
- İstatistikler

## 🏗️ Teknoloji Stack

### Backend
- **FastAPI** 0.111.0
- **SQLAlchemy** 2.0.30 (ORM)
- **PyMySQL** 1.1.1 (MySQL Driver)
- **Python** 3.12
- **Uvicorn** 0.29.0 (ASGI Server)

### Frontend
- **React** 18.3.1
- **React Router** 6.23.1
- **Axios** 1.7.2

### Database
- **MySQL 8.0+**
- UTF8MB4 Turkish Collation

## 📦 Kurulum

### Backend Kurulumu

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate  # Windows

pip install -r requirements.txt
```

### Frontend Kurulumu

```bash
cd frontend
npm install
```

## 🚀 Çalıştırma

### Backend
```bash
cd backend
.venv\Scripts\activate  # Windows
uvicorn main:app --reload --port 8000
```

Backend: http://localhost:8000

### Frontend
```bash
cd frontend
npm start
```

Frontend: http://localhost:3000

## 📊 Veritabanı

```bash
# MySQL bağlantısı
mysql -u root -p

# Veritabanı oluştur
CREATE DATABASE afet_lojistik CHARACTER SET utf8mb4 COLLATE utf8mb4_turkish_ci;

# Schema yükle
mysql -u root -p afet_lojistik < afet_lojistik_schema.sql

# Triggers yükle
mysql -u root -p afet_lojistik < triggers.sql
```

## 👤 Test Hesapları

- **Admin**: admin@afet.gov.tr / Admin1234!
- **Toplama**: toplama@afet.gov.tr / Toplama1234!
- **Dağıtım**: dagitim@afet.gov.tr / Dagitim1234!

## 📁 Proje Yapısı

```
├── backend/
│   ├── main.py           # FastAPI app
│   ├── database.py       # SQLAlchemy config
│   ├── models.py         # Database models
│   ├── schemas.py        # Pydantic schemas
│   ├── auth_utils.py     # Authentication
│   ├── requirements.txt   # Python dependencies
│   └── routers/          # API endpoints
│       ├── admin.py
│       ├── auth.py
│       ├── toplama.py
│       ├── dagitim.py
│       └── notifications.py
├── frontend/
│   ├── package.json
│   ├── public/
│   └── src/
│       ├── App.js
│       ├── api/          # API client
│       ├── pages/        # React pages
│       ├── components/   # Reusable components
│       └── context/      # Auth context
├── afet_lojistik_schema.sql
└── triggers.sql
```

## 🔐 Güvenlik

- JWT Token-based authentication
- Bcrypt password hashing
- Role-based access control (RBAC)
- SQL injection prevention (SQLAlchemy ORM)

## 📝 API Documentation

Backend çalışırken Swagger UI'ye erişebilirsiniz:
- http://localhost:8000/docs

## 🤝 Katkı

Hataları bildirmek veya yeni özellik eklemek için PR açabilirsiniz.

## 📄 Lisans

Bu proje açık kaynaklıdır.

## 📧 İletişim

Sorularınız için lütfen issue açınız.

---

**Son Güncelleme**: 16 Nisan 2026
