#!/bin/bash
set -e

echo "========================================="
echo "Starting HBase Standalone with embedded ZooKeeper"
echo "========================================="

# Java 버전 확인
echo "Java Version:"
java -version

echo ""
echo "HBase Version:"
/opt/hbase/bin/hbase version

echo ""
echo "========================================="

# HBase 데이터 디렉토리 초기화
if [ ! -d "/data/hbase/hbase" ]; then
    echo "Initializing HBase data directory..."
    mkdir -p /data/hbase
fi

# ZooKeeper 데이터 디렉토리 초기화
if [ ! -d "/data/zookeeper" ]; then
    echo "Initializing ZooKeeper data directory..."
    mkdir -p /data/zookeeper
fi

# 로그 디렉토리 생성
mkdir -p /opt/hbase/logs

echo ""
echo "Starting HBase Master..."
echo "Web UI will be available at: http://localhost:16010"
echo "Master RPC Port: 16000"
echo "RegionServer Port: 16020"
echo "ZooKeeper Port: 2181"
echo ""

# HBase Master 시작 (foreground 모드)
exec /opt/hbase/bin/hbase master start
