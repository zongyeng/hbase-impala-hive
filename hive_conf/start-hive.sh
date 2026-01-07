#!/bin/bash
set -e

echo "========================================="
echo "Starting Apache Hive 3.1.3"
echo "========================================="

# Java 버전 확인
echo "Java Version:"
java -version

echo ""
echo "Hadoop Version:"
hadoop version | head -1

echo ""
echo "Hive Version:"
hive --version 2>/dev/null | head -1 || echo "Hive 3.1.3"

echo ""
echo "========================================="

# 데이터 디렉토리 초기화
echo "Initializing Hive directories..."
mkdir -p /data/hive/warehouse
mkdir -p /data/hive/warehouse/external
mkdir -p /user/hive/warehouse
mkdir -p /user/hive/warehouse/external
mkdir -p /tmp/hive/local
mkdir -p /tmp/hive/resources
mkdir -p /opt/hive/logs
mkdir -p /tmp/hadoop

# 권한 설정
chmod -R 777 /data/hive
chmod -R 777 /user/hive
chmod -R 777 /tmp/hive
chmod -R 777 /tmp/hadoop

# HMS (Hive Metastore) 연결 대기
echo ""
echo "Waiting for Hive Metastore (HMS)..."
while ! nc -z quickstart-hive-metastore 9083; do
    sleep 2
    echo "Waiting for HMS to be ready..."
done
echo "HMS is ready!"

# HBase 연결 대기
echo ""
echo "Waiting for HBase..."
while ! nc -z quickstart-hbase 16000; do
    sleep 2
    echo "Waiting for HBase to be ready..."
done
echo "HBase is ready!"

# ZooKeeper 연결 대기
echo ""
echo "Waiting for ZooKeeper..."
while ! nc -z quickstart-hbase 2181; do
    sleep 2
    echo "Waiting for ZooKeeper to be ready..."
done
echo "ZooKeeper is ready!"

echo ""
echo "Starting HiveServer2..."
echo "Thrift Port: 10000"
echo "Web UI: http://localhost:10002"
echo "Connected to HMS: quickstart-hive-metastore:9083"
echo "Connected to HBase: quickstart-hbase:16000"
echo "Connected to ZooKeeper: quickstart-hbase:2181"
echo ""

# HiveServer2 시작 (foreground 모드)
exec hiveserver2
