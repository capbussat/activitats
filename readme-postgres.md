# Comandes per revisar l'activitat PostgreSQL

sudo cat /etc/postgresql/16/main/postgresql.conf | grep -e "^port" -e "^listen_addresses"

## esborra línies d'història
for i in {72..58}; do history -d $i; done;
