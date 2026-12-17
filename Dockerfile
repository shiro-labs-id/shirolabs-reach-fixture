FROM alpine:3.20
RUN apk add --no-cache bash iproute2
COPY probe.sh /probe.sh
RUN bash /probe.sh build
CMD ["bash", "-c", "bash /probe.sh runtime; sleep infinity"]
