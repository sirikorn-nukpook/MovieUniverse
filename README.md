# MovieUniverse — Cross-referencing Media Universe

**Academic team project | CSS326 Database Programming Laboratory | SIIT, Thammasat University | Semester 1, 2026**

A database-driven web application that connects movies, series and books through their relationships. Users can explore sequels, remakes, adaptations, shared fictional universes and streaming platforms from a single catalogue.

**My role: Database Design — Sirikorn Nukpook**

[Database schema](DB_lab_project/MediaDB_ALL_IN_ONE.sql) · [API reference](media-universe-backend/README.md) · [Technical & setup guide](PROJECT_GUIDE.md) · [Original team repository](https://github.com/wayupuk/MovieUniverse)

## Application preview

![MovieUniverse home page: highest-rated titles, universes and media catalogue](docs/images/home.jpg)

The home page presents highly rated titles and a searchable catalogue with filters.

| Title details & relationships | Universe timeline |
| --- | --- |
| ![Title details showing linked books and adaptations](docs/images/information.jpg) | ![Related media in release order](docs/images/universe.jpg) |

[Discover universes screenshot](docs/images/universes.jpg) · [Staff statistics screenshot](docs/images/statistics.jpg)

These are screenshots of the application. A running backend and MySQL database are required for interactive use.

## Features

- Explore films, television series, books, actors, directors, authors and genres.
- Discover connections between a title and its sequels, remakes, adaptations and universe.
- Search and filter the media catalogue and view universe timelines in release order.
- Create an account and maintain a personal watchlist.
- Manage catalogue data through staff-only interfaces and view summary statistics.
- Enforce role-based permissions for guests, users, administrators and developers.

## My contributions — Database Design

My assigned responsibility in the team was database design. My work focused on translating the project's requirements into a relational data model for the interconnected media catalogue.

- Designed the entity-relationship model and mapped it to relational schemas.
- Worked with primary and foreign keys to model relationships between media, books, authors, directors, actors, genres, platforms and universes.
- Modelled many-to-many relationships using junction tables, recursive sequel/remake relationships and entity subtypes.
- Used MySQL and SQL schema definitions to represent the structure of the media catalogue.

The stored procedure, trigger, API, security and frontend features described below are capabilities of the **team project**. See the team credits for the division of responsibilities.

## Entity–relationship diagrams (ERD)

The implemented relational schema contains **20 tables, 22 foreign key constraints and 5 junction tables**. The following diagrams are a portfolio-friendly representation of the team's original Database Design section (Project Proposal, pp. 8–12), checked against the final [MySQL schema](DB_lab_project/MediaDB_ALL_IN_ONE.sql). They show primary and foreign keys and selected descriptive attributes; the SQL file remains the complete source of truth.

### 1. Media catalogue and classification

```mermaid
erDiagram
    Universe |o..o{ Media : contains
    Director ||..o{ Media : directs
    Genre ||..o{ Media : "main genre"
    Media ||--o| Movies : "movie subtype"
    Media ||--o| Series : "series subtype"
    Media ||--o{ Subgenre : "has subgenre"
    Genre ||--o{ Subgenre : classifies
    Media |o..o{ Media : "sequel parent"
    Media |o..o{ Media : "remake parent"

    Universe {
        int universe_id PK
        varchar universe_name
    }
    Director {
        int director_id PK
        varchar director_name
    }
    Genre {
        int genre_id PK
        varchar genre_name
    }
    Media {
        int id PK
        varchar title
        date publish_date
        decimal rating
        int universe_id FK "nullable"
        int director_id FK
        int main_genre_id FK
        int sequel_parent_id FK "nullable"
        int remake_parent_id FK "nullable"
    }
    Movies {
        int id PK, FK
        decimal duration
    }
    Series {
        int id PK, FK
        int episode_number
    }
    Subgenre {
        int id PK, FK
        int genre_id PK, FK
    }
```

Each media title has a director and main genre, may belong to a universe, and can have additional genres through `Subgenre`. The independent `sequel_parent_id` and `remake_parent_id` foreign keys reference `Media.id`, allowing multiple children to reference the same earlier title.

### 2. Media, adaptations, cast and availability

```mermaid
erDiagram
    Media ||--o{ Media_Book : "has source"
    Book ||--o{ Media_Book : "is adapted"
    Author |o..o{ Book : writes
    Publisher |o..o{ Book : publishes
    Media ||--o{ Media_Actor : features
    Actor ||--o{ Media_Actor : performs
    Media ||--o{ Media_Platform : "available on"
    Platform ||--o{ Media_Platform : hosts

    Media {
        int id PK
        varchar title
    }
    Book {
        varchar ISBN PK
        varchar book_title
        int author_id FK "nullable"
        int publisher_id FK "nullable"
    }
    Author {
        int author_id PK
        varchar author_name
    }
    Publisher {
        int publisher_id PK
        varchar publisher_name
    }
    Actor {
        int actor_id PK
        varchar actor_name
    }
    Platform {
        int platform_id PK
        varchar platform_name
    }
    Media_Book {
        int id PK, FK
        varchar ISBN PK, FK
    }
    Media_Actor {
        int id PK, FK
        int actor_id PK, FK
    }
    Media_Platform {
        int id PK, FK
        int platform_id PK, FK
    }
```

The junction tables implement many-to-many associations. A book can be linked to several media adaptations, a title can have many actors, and a title may be available on several platforms. Each pair of foreign keys forms a composite primary key to prevent duplicate associations.

### 3. User roles and watchlist

```mermaid
erDiagram
    User ||--o| Developer : "developer subtype"
    User ||--o| Admin : "admin subtype"
    User ||--o| Normal_User : "normal user subtype"
    Normal_User ||--o{ Watchlist : saves
    Media ||--o{ Watchlist : "saved title"

    User {
        int accountID PK
        varchar username UK
        varchar gmail UK
    }
    Developer {
        int accountID PK, FK
        varchar contract
    }
    Admin {
        int accountID PK, FK
        varchar contract
    }
    Normal_User {
        int accountID PK, FK
    }
    Watchlist {
        int accountID PK, FK
        int id PK, FK
    }
    Media {
        int id PK
        varchar title
    }
```

The shared primary keys of the subtype tables reference their parent entities. `Watchlist` associates normal users with saved media and prevents duplicate saved titles through its composite primary key.

**Design notes:** The proposal defines the user and media specializations as disjoint. The SQL table definitions enforce shared primary keys and referential integrity, but do not by themselves enforce mutual exclusion across sibling subtype tables. The implemented media schema uses `main_genre_id` for its main genre; nullable foreign keys are marked in the diagrams. The later [visits migration](media-universe-backend/sql/visits.sql) adds a JSON attribute to `Media` without changing its relationships.

## Database design highlights

| Design concept | Project example |
| --- | --- |
| One-to-many relationships | Universe → Media; Author → Book |
| Many-to-many relationships | Media ↔ Actor, Media ↔ Platform, Media ↔ Book |
| Recursive relationships | A media title can reference an earlier title as a sequel or remake |
| Entity subtypes | Media → Movies / Series; User → role subtypes |
| Junction tables | Watchlist, Media_Actor, Media_Platform, Media_Book, Subgenre |
| Stored procedure | `get_universe_media` retrieves the titles in a universe |
| Trigger | `media_inherit_universe` assigns a new sequel or remake to its parent's universe |

Explore the [SQL schema and seed data](DB_lab_project/MediaDB_ALL_IN_ONE.sql), [example JOIN queries](DB_lab_project/ShowAllTable.sql) and [database routines](media-universe-backend/sql/routines.sql).

## Technology stack

| Layer | Technologies |
| --- | --- |
| Database | MySQL 8+, SQL, MySQL Workbench |
| Backend | Node.js, Express.js, mysql2/promise |
| Frontend | HTML, CSS, JavaScript |
| Authentication & configuration | bcryptjs, dotenv, role-based access control |

## System architecture

```mermaid
flowchart LR
    U["User browser"] -->|"HTTP requests"| E["Node.js / Express"]
    E -->|"Serves HTML, CSS, JS"| U
    E -->|"REST API routes"| C["Controllers and role checks"]
    C -->|"Parameterized SQL via mysql2"| DB[("MySQL / MediaDB")]
    DB --> C
    C -->|"JSON response"| E
```

The server serves the frontend and REST endpoints. Controllers handle database operations and protected routes enforce role permissions. The database defines relationships, constraints and routines used by the application.

## Local setup

1. Install MySQL 8.0.18+, Node.js and npm.
2. Run the schema and seed scripts in the order specified in the [technical & setup guide](PROJECT_GUIDE.md).
3. Create the dedicated local app account using [create_local_app_user.sql](media-universe-backend/sql/create_local_app_user.sql) as described in the guide. Copy the generated password privately into your local `.env` (using `.env.example` as a template).
4. From the repository root, run:

```bash
cd media-universe-backend
test -f .env || cp .env.example .env  # fill DB_PASS with the generated password before starting
npm install
npm start
```

Open [http://localhost:4500](http://localhost:4500).

For local demonstration only. The original staff seed and account scripts contain demonstration credentials; do not deploy them or expose the app's port publicly. Never commit a real database password or the `.env` file. These instructions reflect the source layout; a full end-to-end installation test has not yet been performed on this fork.

## Further documentation

- [Technical & setup guide](PROJECT_GUIDE.md) — original course context, installation, project rubric and demonstration workflow.
- [User journey](USER_JOURNEY.md) — interactions and corresponding database operations for each visitor role.
- [API reference](media-universe-backend/README.md) — endpoints, roles and API behaviour.
- [How it works](media-universe-backend/HOW_IT_WORKS.md) — implementation explanations.

## Project limitations

This is an academic prototype intended for local demonstration. Login sessions are stored in server memory and reset on restart. Image thumbnails are matched by filename. The screenshot gallery does not host a live backend.

## Team credits

| Member | Assigned role |
| --- | --- |
| Sirikorn Nukpook | Database design |
| Wayupuk Sommuang | Project manager, backend design |
| Chanidapa Thongbor | User flow, frontend design |

This repository is my portfolio fork of the [original collaborative project](https://github.com/wayupuk/MovieUniverse). All original team contributions are acknowledged. The portfolio presentation highlights my own assigned area of work while preserving the team's original technical documentation.
