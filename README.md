# Serisara - සැරිසරා

Sri Lankan travel guide and multi-stop route planner with estimated arrival times, hidden places and offline guides.

This is the main repository. It pins a tested commit of each service as a Git submodule and holds the system-level documentation.

**[See every screen of the app →](SCREENS.md)** 28 screens in a phone, each with its name and what it does.

**[Download the Android app →](https://github.com/ChamathDilshanC/serisara/releases/latest/download/serisara.apk)** A test build with sample data from the newest [release](https://github.com/ChamathDilshanC/serisara/releases). The first one appears once Expo has built release 0.1.0.

This repository is public. The backend, the app and the website are in private repositories ([ADR 0016](docs/ADR/0016-public-main-repository.md)), so their links and the pictures of the screens open only for people with access.

| Repository | Path | What it is | Status |
| --- | --- | --- | --- |
| `serisara` | `.` | System docs, decisions, shared scripts | Active |
| [`serisara-backend`](https://github.com/ChamathDilshanC/serisara-backend) | `apps/backend` | FastAPI service, Supabase database | Version 1 API implemented, deployed for testing |
| [`serisara-mobile`](https://github.com/ChamathDilshanC/serisara-mobile) | `apps/mobile` | Expo (React Native) app | Version 1 screens implemented, development builds only, no store build yet |
| [`serisara-web`](https://github.com/ChamathDilshanC/serisara-web) | `apps/web` | Next.js product website | Implemented; hosting on Vercel is set up by the owner |

## What it does

Serisara plans trips of 2 to 10 stops across Sri Lanka, shows the route with an estimated arrival time for each stop, and suggests hidden places near you. It shows what lies around any town, and the weather there and at each stop. Google Maps or Waze opens for the map, live traffic and navigation. The backend makes every call to the map provider, so its key and the daily limit stay under server control. See [the PRD](docs/PRD.md) for scope and the status of each requirement.

**Stack:** FastAPI on Python 3.12, Supabase Postgres with PostGIS, Upstash Redis, Geoapify with OpenStreetMap data, weather from MET Norway, Vercel. The app uses Expo and NativeWind.

## Get the code

```bash
git clone --recurse-submodules https://github.com/ChamathDilshanC/serisara.git
cd serisara
git config submodule.recurse true
git config push.recurseSubmodules check
```

You need Git, [uv](https://docs.astral.sh/uv/), Node.js and a running Docker. Then prepare everything for local work:

```bash
bash scripts/bootstrap.sh
```

The script fetches missing submodules, installs the Python and Node packages, creates each `.env` from its example, and starts Supabase and Redis in Docker. You can run it again at any time; it keeps your `.env` and your checked-out branches. On Windows, run it in Git Bash.

Run, test and deploy instructions are in the [backend README](https://github.com/ChamathDilshanC/serisara-backend#readme), the [mobile README](https://github.com/ChamathDilshanC/serisara-mobile#readme) and the [website README](https://github.com/ChamathDilshanC/serisara-web#readme).

## Documentation

Start with the [documentation index](docs/README.md).

- [Product requirements](docs/PRD.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Design system](docs/DESIGN_SYSTEM.md)
- [Brand guide](docs/BRAND.md) with the logo
- [Brand Book](docs/BRAND_BOOK.md): logo, colour, type, photography, motion and voice
- [Roadmap](docs/ROADMAP.md)
- [Mobile app](docs/MOBILE.md)
- [Screens of the app](SCREENS.md)
- [Changelog](CHANGELOG.md)

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [AGENTS.md](AGENTS.md). Each task uses its own branch and pull request, and branches are kept after merging.

## License

No license has been chosen. All rights are reserved until one is added.
