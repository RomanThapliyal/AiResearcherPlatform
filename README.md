# 🧪 AI Research & Development Platform

### A Java web app where admins run the lab and researchers do the research

**🧠 Manage users, resources and projects. Upload datasets, train models, log experiments and collaborate, all in one place.**

[![Java](https://img.shields.io/badge/Java-007396?style=for-the-badge&logo=openjdk&logoColor=white)](https://www.java.com/)
[![Servlets](https://img.shields.io/badge/Servlet%20%2B%20JSP-4.0-0b7a84?style=for-the-badge)](https://jakarta.ee/)
[![Tomcat](https://img.shields.io/badge/Tomcat-9.0-F8DC75?style=for-the-badge&logo=apachetomcat&logoColor=black)](https://tomcat.apache.org/)
[![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com/)
[![Roles](https://img.shields.io/badge/Roles-Admin%20%7C%20Researcher-14213d?style=for-the-badge)](#-roles-and-features)
[![Status](https://img.shields.io/badge/Status-Complete-1f7a4d?style=for-the-badge)](#-future-plans)

[Overview](#-overview) • [Features](#-roles-and-features) • [Screenshots](#-screenshots) • [Architecture](#-architecture) • [Database](#-database) • [Quick Start](#-quick-start) • [Troubleshooting](#-troubleshooting) • [Future Plans](#-future-plans) • [Team](#-team)

---

## 🔭 Overview

AI research groups keep datasets, experiment results, GPUs and collaborators in scattered places. This platform puts them in one system with two roles.

| Role | What they do |
| ---- | ------------ |
| 🛡️ **Admin** | Manages users, resources and projects, watches usage, approves collaboration requests |
| 🔬 **Researcher** | Uploads datasets, trains models and watches progress, logs experiments, joins projects |

Built with **plain Java**: Servlets and JSP on Tomcat 9, MySQL through JDBC, no framework.

---

## ✨ Roles and Features

> Click a section to open it.

<details>
<summary><b>🧑‍💻 Everyone (both roles)</b></summary>

| Feature | Description |
| ------- | ----------- |
| 🔐 **Register and log in** | Role-based sessions, clear message on a wrong email or password |
| 📊 **Dashboard** | Admin: counts of users, projects and requests waiting. Researcher: dataset, model and request counts plus a four-step guide |
| 🙍 **Profile** | Bio, contact info and a profile picture |
| 🖼️ **Clickable people** | Every picture with a name opens that person's profile page |
| 📁 **Project page** | Description, status and team for any project |
| 🎨 **Smart tables** | Sortable columns, search on long tables, colour-coded status badges |

</details>

<details>
<summary><b>🛡️ Admin</b></summary>

| Page | What the admin can do |
| ---- | --------------------- |
| 👥 **Users** | List, add and delete users (no Delete button on your own row) |
| 🖥️ **Resources** | Add and delete compute resources such as GPUs with a status: Available, In use, Maintenance |
| 📁 **Projects** | Create, update and delete projects. Pick team members with a search-as-you-type box (name, email or ID) |
| 📈 **Usage Logs** | Usage table and a bar chart per resource (Chart.js) |
| 🤝 **Collaborations** | See every request and set it to Pending, Accepted or Rejected |

</details>

<details>
<summary><b>🔬 Researcher</b></summary>

| Page | What the researcher can do |
| ---- | -------------------------- |
| 📦 **Datasets** | Upload a data file with the file picker, delete datasets that no model uses |
| 🧠 **Models** | Start training and watch a live progress bar go from Pending to Training to Complete |
| 🧾 **Experiments** | Log parameters, results and a performance metric for a model |
| 🤝 **Collaborations** | My Projects with team members, search all projects, request to join, withdraw a request |

</details>

---

## 📸 Screenshots

<details>
<summary><b>🔑 Login and register</b></summary>

![Login](screenshots/login.png)
![Register](screenshots/register.png)

</details>

<details>
<summary><b>🛡️ Admin views</b></summary>

### 📊 Dashboard
![Admin dashboard](screenshots/admin-dashboard.png)

### 👥 Users
![Users](screenshots/admin-users.png)

### 🖥️ Resources
![Resources](screenshots/admin-resources.png)

### 📁 Projects
![Projects](screenshots/admin-projects.png)

### 📈 Usage Logs
![Usage logs](screenshots/admin-usage.png)

### 🤝 Collaborations
![Admin collaborations](screenshots/admin-collaborations.png)

</details>

<details>
<summary><b>🔬 Researcher views</b></summary>

### 📊 Dashboard
![Researcher dashboard](screenshots/researcher-dashboard.png)

### 📦 Datasets
![Datasets](screenshots/researcher-datasets.png)

### 🧠 Models (training in progress)
![Models](screenshots/researcher-models.png)

### 🧾 Experiments
![Experiments](screenshots/researcher-experiments.png)

### 🤝 Collaborations
![Researcher collaborations](screenshots/researcher-collaborations.png)

### 🙍 Profile
![Profile](screenshots/profile.png)

</details>

---

## 🏗️ Architecture

The app is built in six layers, and each layer does one job.

```
 Browser
    │  click / form
    ▼
┌────────────┐   JSP / HTML      what the user sees
│    View    │
└─────┬──────┘
      ▼
┌────────────┐   Servlets        check login + role, call a service
│ Controller │
└─────┬──────┘
      ▼
┌────────────┐   Services        business rules
│  Service   │──────────────┐
└─────┬──────┘              ▼
      │              ┌────────────┐   ModelTrainingTask
      │              │   Thread   │   background training job
      ▼              └─────┬──────┘
┌────────────┐             │
│    DAO     │◄────────────┘      JDBC + SQL, one class per table
└─────┬──────┘
      ▼
┌────────────┐
│   MySQL    │   ai_research_platform
└────────────┘
```

| Layer | Folder | Role |
| ----- | ------ | ---- |
| 🧱 **Model** | `src/model` | Plain Java objects: User, Profile, Resource, Project, Dataset, MLModel, Experiment, Collaboration, UsageLog |
| 🗄️ **DAO** | `src/dao` | SQL and JDBC for each table |
| ⚙️ **Service** | `src/service` | AdminService, ResearcherService, AuthService |
| 🧵 **Thread** | `src/thread` | ModelTrainingTask runs each training in the background |
| 🚦 **Servlet** | `src/servlet` | 16 servlets, one per page or action |
| 🖼️ **View** | `src/webapp` | JSP and HTML pages, `css/style.css`, `js/avatar.js` |

### 🧵 How model training works

Training is **simulated**. A background thread adds 10 percent every second and writes it to the database, and the page reloads itself while any model is still training.

```
 PENDING ──► TRAINING ──► COMPLETE
              +10% / sec     100%
```

### 🤝 How collaboration works

```
 Researcher requests ──► PENDING ──► admin decides ──► ACCEPTED  (joins the team)
                            │                      └─► REJECTED
                            └── researcher withdraws
```

### 📂 Project structure

```
AiResearcherPlatform/
├── database/
│   └── schema.sql    database setup
├── lib/              MySQL Connector/J and servlet-api jars
├── screenshots/      images used in this README
└── src/
    ├── model/        data classes
    ├── dao/          database access
    ├── service/      business rules
    ├── thread/       background training task
    ├── servlet/      16 servlets
    ├── util/         DBConnection
    └── webapp/
        ├── WEB-INF/  web.xml and compiled classes
        ├── css/      style.css
        ├── js/       avatar.js
        └── *.jsp     pages and HTML
```

---

## 🗄️ Database

Ten tables in `ai_research_platform`.

```
users ──┬── profiles          (1 to 1, deleted with the user)
        ├── resources ─────── usage_logs
        ├── projects ──┬───── project_team ── users
        │              └───── collaborations ── users
        ├── datasets ──────── models ─────── experiments
        └── (owner of datasets, models, experiments)
```

| Table | Stores |
| ----- | ------ |
| `users` | Accounts with role ADMIN or RESEARCHER |
| `profiles` | Bio and contact info |
| `resources` | Compute resources and their status |
| `projects` | Research projects |
| `project_team` | Which users are on which project |
| `datasets` | Uploaded files (name, description, path) |
| `models` | Model name, dataset, parameters, training status and progress |
| `experiments` | Parameters, result and performance metric per model |
| `collaborations` | Requests to join a project: PENDING, ACTIVE or CLOSED |
| `usage_logs` | Resource usage history |

**Cascade rules.** Deleting a project also removes its team and requests. Deleting a user removes their profile and team memberships. A dataset that a model uses cannot be deleted.

---

## 🚀 Quick Start

### ✅ Requirements

| Tool | Version |
| ---- | ------- |
| ☕ JDK | 11 or newer |
| 🐱 Apache Tomcat | 9.0.x |
| 🐬 MySQL | 8.x |
| 🔌 MySQL Connector/J and Servlet API jars | already in the `lib` folder |

### 1️⃣ Clone

```bash
git clone https://github.com/RomanThapliyal/AiResearcherPlatform.git
cd AiResearcherPlatform
```

### 2️⃣ Create the database

> ⚠️ `database/schema.sql` starts with `DROP DATABASE IF EXISTS`, so it **erases** an existing `ai_research_platform` database. Use it for a fresh setup only.

```bash
mysql -u root -p < database/schema.sql
```

### 3️⃣ Add your MySQL login

Open `src/util/DBConnection.java` and set your own MySQL user and password. The URL points at `jdbc:mysql://localhost:3306/ai_research_platform`.

```java
// in DBConnection.java
// user:     your MySQL user (for example root)
// password: "xxxx"   <-- replace with your own password
```

> 🔒 Never commit your real password.

### 4️⃣ Compile

From the project folder in PowerShell:

```powershell
javac -cp ".\src\webapp\WEB-INF\classes;.\lib\*" -d .\src\webapp\WEB-INF\classes (Get-ChildItem -Recurse .\src -Filter *.java | ForEach-Object FullName)
```

### 5️⃣ Deploy to Tomcat

```powershell
$tomcat = "C:\path\to\apache-tomcat-9.0.x"
New-Item -ItemType Directory -Force "$tomcat\webapps\webapp" | Out-Null
Copy-Item ".\src\webapp\*" "$tomcat\webapps\webapp\" -Recurse -Force
```

### 6️⃣ Start Tomcat and open the app

```powershell
& "$tomcat\bin\startup.bat"
```

Open 👉 **http://localhost:8080/webapp/**

### 7️⃣ Create the first admin

The database starts empty. Add an admin with SQL, then log in with it:

```sql
USE ai_research_platform;
INSERT INTO users (name, email, password, role)
VALUES ('Admin', 'admin@example.com', 'choose-a-password', 'ADMIN');
```

Other people can register themselves on the register page, or the admin can add them from the Users page.

### 📁 Where uploads go

| What | Folder |
| ---- | ------ |
| Datasets | `<your home folder>/ai_platform_uploads/` |
| Profile pictures | `<your home folder>/ai_platform_uploads/profile_pictures/` |

The folders are created automatically on the first upload.

---

## 🛠️ Troubleshooting

<details>
<summary><b>🐢 I changed a servlet but nothing changed</b></summary>

Recompile, copy the `.class` files to Tomcat's `webapps/webapp/WEB-INF/classes`, and restart Tomcat. JSP, CSS and JS changes only need a copy and a hard refresh (`Ctrl + Shift + R`).

</details>

<details>
<summary><b>🧟 Tomcat is stuck on "Stopping" or still serves old code</b></summary>

Stop only the Tomcat process, not every Java process:

```powershell
Get-CimInstance Win32_Process -Filter "Name='java.exe'" | Where-Object { $_.CommandLine -like '*catalina*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
```

</details>

<details>
<summary><b>🔗 "Cannot delete or update a parent row"</b></summary>

A foreign key is protecting data that other tables use, for example a dataset used by a model. Remove the dependent rows first.

</details>

<details>
<summary><b>🎨 The page looks unstyled</b></summary>

Copy `css/style.css` and `js/avatar.js` to Tomcat and hard-refresh. The fonts and the usage chart load from the internet, so they need a connection.

</details>

---

## 🔮 Future Plans

- [ ] 🧬 Real model training instead of the simulated progress
- [ ] 🔒 Hash passwords
- [ ] 🔗 Tie models and experiments to projects
- [ ] ✏️ Edit name, email and password from the profile page
- [ ] 📧 Email notifications for collaboration requests
- [ ] ☁️ Shared or cloud storage for uploads

---

## 👥 Team

| Member |
| ------ |
| **Roman Thapliyal** |
| **Anurag Sharma** |
| **Himanshu Chauhan** |
| **Dhruv Sharma** |

---

## 📚 About

A Java project built for the GUVI × Galgotias University course.

> 🧪 *Where research gets organised.*

⭐ If you found the project interesting, consider giving it a star!

**Made with ☕ and a lot of debugging.**
