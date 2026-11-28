# docker-vela

Contenedor de desarrollo de **Central VELA**. Vive junto al repositorio, no dentro:

```
Programacion/
├── vela-privado/              ← datos reales de un cliente; se monta en /privado, SOLO LECTURA (nunca en git)
└── SEGURIDADRCJ/
    ├── docker-vela/           ← esta carpeta
    ├── central-vela/          ← se monta en /workspace
    ├── docker-malla/
    └── central-malla/
```

## Qué trae

| Servicio | Qué es | Puertos (Windows → contenedor) |
|---|---|---|
| `vela` | Ubuntu 24.04, Python 3.12, Node 22.12.0, cliente MariaDB, mdbtools, zona `America/Mexico_City` | 8300 API, 5275 Vite, 8301 API de pruebas |
| `mariadb` | MariaDB 10.11, base `vela`, datos en el volumen `mariadb-datos` | 3307 → 3306 |

**Es la especificación del servidor de producción** (Ubuntu 24.04, Python 3.12, MariaDB). Si divergen,
el contenedor deja de servir para probar. Producción no lleva Node: recibe el `dist/` compilado.

## Datos privados: `/privado` (solo lectura)

`../../vela-privado/` (en `Programacion/`, un nivel arriba de `SEGURIDADRCJ`) guarda los datos reales del primer cliente (el respaldo `.mdb` del GS-01, la base y los CSV
de la app anterior, los planos). Vive **fuera** del repositorio y nunca entra a git.

- En el contenedor aparece como `/privado`, montado **`:ro`**: ni el contenedor ni el agente pueden
  modificarlo. Lo temporal (por ejemplo la copia del `.mdb` antes de abrirlo) va a `/tmp`.
- Al cambiar el compose hay que **recrear** el contenedor: `docker compose up -d`. Detiene los `make api` y
  `make web` que estuvieran corriendo; se vuelven a lanzar. La base de datos y el repo no se tocan.
- Si la carpeta no existe, Docker la crea vacía; no pasa nada y `/privado` queda sin datos.

## Bases de datos de desarrollo

| Base | Para qué | La crea |
|---|---|---|
| `vela` | Trabajo (`make api`, `make web`). Puede tener los datos reales | La imagen de MariaDB |
| `vela_test` | `make test`, `make demo`, `make api-pruebas`: **se vacía sin avisar** | `make esquema-pruebas` (en el repo) |
| `vela_<copia>` | Probar algo que escribe con una copia de `vela` | `make clonar-base COPIA=…` (en el repo) |

## Credenciales de desarrollo (solo locales)

| Usuario | Contraseña | Permisos |
|---|---|---|
| `root` | `vela_root_dev` | Todo. Lo usa `make esquema` del repo |
| `vela_app` | `vela_dev` | **Todo sobre `vela`** (lo da la imagen) y sobre cada `vela_<algo>` que crea `bases.sh`, para que pytest pueda limpiar su base. En producción solo tiene los GRANT de `001_inicial.sql` (hechos: SELECT e INSERT) |

## Arrancar

Requisitos en Windows: WSL 2, Docker Desktop y `make` (`winget install ezwinports.make`).

```bash
cd docker-vela
make build
make up

cd ../central-vela
cp backend/.env.ejemplo backend/.env
make instalar
make esquema
make usuario USUARIO=admin CLAVE='elige-una' ROL=administrador
make verificar
make api    # terminal 1 → http://localhost:8300/api/salud
make web    # terminal 2 → http://localhost:5275
```

Sin `make` en Windows: `docker compose up -d` aquí, y luego `docker compose exec vela bash` y, adentro,
`make <objetivo>` en `/workspace` (el Makefile del repo detecta que ya está dentro).

## Historia

- **2026-10-31:** rehecho en la PC SistemasRCJ a partir de lo que espera `central-vela` (su `Makefile`,
  `backend/.env.ejemplo`, `DEPENDENCIAS.md`, `PLAN-PRODUCTO/06-metodo.md` §4). El original de la otra PC
  no se pudo traer.
  - **[S]** MariaDB 10.11: la de Ubuntu 24.04. Igualarla a la versión del cliente cuando se conozca.
  - **[S]** `vela_app` con todo sobre `vela`: se dedujo porque pytest borra hechos con el usuario del
    `.env`.
  - `mdbtools` ya viene en la imagen (era un pendiente del relevo).
- **2026-10-31 (noche):** se agrega el volumen `../vela-privado:/privado:ro` y se documentan las bases
  `vela` / `vela_test`. Motivo: las pruebas vacían todas las tablas de su base y los datos reales del cliente
  van a cargarse en `vela`; ver `central-vela/CLAUDE.md` §2 («Fuera de git»).
