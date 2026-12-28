#!/bin/sh

set -e

python manage.py wait_for_db
python manage.py collectstatic --noinput
python manage.py migrate

if [ -n "$PORT" ]; then
    uwsgi --http :"$PORT" --workers 2 --threads 2 --master \
        --enable-threads --die-on-term --module app.wsgi
else
    uwsgi --socket :9000 --workers 2 --threads 2 --master \
        --enable-threads --die-on-term --module app.wsgi
fi
