#!/bin/sh
set -eu

BIN=/opt/kafka/bin
BOOTSTRAP_SERVER=kafka:9092

create_topic() {
  "$BIN/kafka-topics.sh" --bootstrap-server "$BOOTSTRAP_SERVER" --create --if-not-exists \
    --topic "$1" --partitions "$2" --replication-factor 1
}

create_topic users 3

"$BIN/kafka-topics.sh" --bootstrap-server "$BOOTSTRAP_SERVER" --list
