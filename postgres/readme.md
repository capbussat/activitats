# Activitar RA2 PostgreSQL 
2026
## Algunes comandes per fer comprovacions
# Comandes per revisar l'activitat PostgreSQL
ping -c 4 -w 2 1.2.3.4;",

if ! command -v psql >/dev/null 2>&1; then echo 'Error: psql no està instal·lat.' >&2; exit 1 ; fi;

if ! systemctl is-active --quiet postgresql; then echo 'Error: El servei PostgreSQL no està en execució.' >&2 ;  exit 1; fi;

if ! sudo -u postgres psql -c \"SELECT version();\"; then echo \"Error: El servei PostgreSQL no està en execució.\" >&2 ;  exit 1; fi;

if [ ! -f /etc/postgresql/16/main/postgresql.conf ]; then echo \"Error: El fitxer postgresql.conf NO existeix.\" >&2 ;  exit 1; fi;

free -h; 
sudo cat /etc/postgresql/16/main/postgresql.conf | grep -e "^shared_buffers" -e "^effective_cache_size" -e "^work_mem"  -e "^maintenance_work_mem " 

if  ! sudo -u isard psql -d postgres -c \"SELECT 1;\" ; then echo \"Error: l'usuari isard no existeix.\" > /dev/null 2>&1; exit 1; fi;

if  sudo -u postgres psql -d postgres -c \"SHOW listen_addresses;\" | grep -q \"localhost\" ; then echo \"Error no s'ha configutat listen_address\"; exit 1; fi;

if  sudo -u postgres psql -d postgres -c \"SHOW port;\" | grep -q \"5432\" ; then echo \"Error no s'ha canviat el port\"; exit 1; fi;

sudo cat /etc/postgresql/16/main/postgresql.conf | grep -e "^port" -e "^listen_addresses"


## esborra línies d'història
for i in {72..58}; do history -d $i; done;
