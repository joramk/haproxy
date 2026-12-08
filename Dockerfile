ARG		HAPROXY_VERSION
FROM		haproxytech/haproxy-alpine:${HAPROXY_VERSION}
ARG		VCS_REF
ARG		BUILD_DATE
MAINTAINER	Joram Knaack <joramk@gmail.com>
LABEL		org.label-schema.build-date=$BUILD_DATE \
		org.label-schema.vcs-url="https://github.com/joramk/haproxy.git" \
		org.label-schema.vcs-ref=$VCS_REF \
		org.label-schema.schema-version="1.0.0-rc1" \
		org.label-schema.name="HAProxy $HAPROXY_VERSION" \
		org.label-schema.description="HAProxy $HAPROXY_VERSION-$VCS_REF/$TARGETPLATFORM" \
		org.label-schema.vendor="Joram Knaack" \
		org.label-schema.build-date=$BUILD_DATE \
		org.label-schema.docker.cmd="docker run -d -p 80:80 -p 443:443 -v haproxy.cfg:/usr/local/etc/haproxy/haproxy.cfg joramk/haproxy"
ENV		container=docker

COPY		assets		/usr/local

RUN		apk add --no-cache certbot bash ; \
		mkdir -p /usr/local/etc/haproxy/letsencrypt /usr/local/etc/letsencrypt ; \
		ln -s /usr/local/etc/haproxy /etc/haproxy ; \
		ln -s /usr/local/etc/letsencrypt /etc/letsencrypt ; \
		rm -rf /var/cache/apk/* ; \
		chmod +x /usr/local/sbin/*

RUN		haproxy -vv
EXPOSE		80 443
HEALTHCHECK CMD	kill -0 1 || exit 1
STOPSIGNAL	SIGUSR1
VOLUME		[ "/etc/haproxy", "/etc/letsencrypt" ]
#ENTRYPOINT	[ "docker-entrypoint.sh" ]
CMD		[ "haproxy", "-V", "-W", "-f", "/usr/local/etc/haproxy/haproxy.cfg" ]
