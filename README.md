# Multiman 🛠️

O platformă web Java (JSP/Servlets) robustă și intuitivă, concepută pentru a conecta clienții cu meșteri și profesioniști calificați pentru diverse lucrări de construcții, reparații și servicii la domiciliu.

## 🚀 Caracteristici principale

- **Sistem de Autentificare și Roluri**: Gestionare diferențiată pentru **Client**, **Meșter** și **Administrator**.
- **Gestionare Anunțuri**: Posibilitatea clienților de a adăuga, edita sau șterge anunțuri pentru diverse lucrări și servicii.
- **Specializări și Categorie**: Organizarea meșterilor pe domenii de activitate și specializări (ex: construcții, instalații, renovări).
- **Sistem de Recenzii**: Evaluarea calității serviciilor oferite de meșteri prin note și comentarii lăsate de clienți.
- **Verificări Administrative**: Flux de aprobare și verificare administrativă pentru conturile de meșteri și anunțuri.
- **Interfață Web Dinamică**: Dezvoltată cu pagini JSP, integrând elemente de design moderne și imagini de prezentare.

---

## 🛠️ Arhitectura Proiectului & Tehnologii

Proiectul este structurat ca o aplicație web Java clasică pentru servere de tip Apache Tomcat / Eclipse WTP:

- **Limbaj / Platformă**: Java (JDK), JSP (JavaServer Pages), Servlets
- **Bază de date / Helpers**: `DatabaseHelper`, clase DAO/Helper dedicate pentru entități (`AnuntHelper`, `LoginHelper`, `ProfilHelper`, etc.)
- **Entități Principale (Model)**:
  - `Admin`, `Client`, `Mester`, `Cont`
  - `Anunt`, `Lucrare`, `Specializare`, `MesterSpecializare`
  - `Recenzie`, `Adresa`
- **Interfață Frontend**: Fișiere JSP (`index.jsp`, `login.jsp`, `anunt.jsp`, `adaugareAnunt.jsp`, `categorie.jsp`, `contact.jsp`, `despre.jsp`, etc.)

---

## 📁 Structura Directorilor

```text
Multiman/
├── .settings/
├── build/
│   └── classes/           # Clasele compilate (Admin.class, Mester.class etc.)
├── src/
│   └── main/
│       ├── java/          # Codul sursă Java (Entități, DatabaseHelper, Helperi)
│       └── webapp/        # Fișierele JSP, pagini web și resurse statice (pics/)
├── .classpath
└── .project
