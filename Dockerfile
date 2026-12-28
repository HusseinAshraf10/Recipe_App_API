# syntax=docker/dockerfile:1
FROM python:3.9-alpine3.13
LABEL maintainer="Hussein Ashraf"

ENV PYTHONUNBUFFERED=1

EXPOSE 8000
ARG DEV=false

COPY ./scripts /scripts

RUN python -m venv /py && \
    /py/bin/pip install --default-timeout=100 --retries=10 --upgrade pip

RUN apk add --update --no-cache postgresql-client jpeg-dev && \
    apk add --update --no-cache --virtual .tmp-build-deps \
        build-base postgresql-dev musl-dev zlib zlib-dev linux-headers

COPY ./requirements.txt /tmp/requirements.txt
COPY ./requirements.dev.txt /tmp/requirements.dev.txt

RUN --mount=type=cache,target=/root/.cache/pip \
    /py/bin/pip install --default-timeout=100 --retries=10 -r /tmp/requirements.txt && \
    if [ "$DEV" = "true" ]; then \
        /py/bin/pip install --default-timeout=100 --retries=10 -r /tmp/requirements.dev.txt ; \
    fi && \
    apk del .tmp-build-deps && \
    rm -rf /tmp

RUN adduser \
        --disabled-password \
        --no-create-home \
        django-user && \
    mkdir -p /vol/web/media && \
    mkdir -p /vol/web/static && \
    chown -R django-user:django-user /vol && \
    chmod -R 755 /vol && \
    chmod -R +x /scripts

COPY ./app /app
WORKDIR /app
ENV PATH="/scripts:/py/bin:$PATH"

USER django-user

CMD ["run.sh"]
