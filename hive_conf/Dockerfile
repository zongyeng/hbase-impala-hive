FROM ubuntu:22.04

# 메타데이터
LABEL maintainer="your-email@example.com"
LABEL description="Apache Hive 3.1.3 with Hadoop 3.1.1 and HBase integration"

# 환경변수 설정
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Seoul

# 필수 패키지 설치
RUN apt-get update && \
    apt-get install -y \
        wget \
        curl \
        procps \
        net-tools \
        netcat-openbsd \
        python3 \
        vim \
        nano \
        iputils-ping \
        postgresql-client \
        mysql-client \
        sudo && \
    apt-get autoremove -y && \
    apt-get autoclean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Java 설치
COPY zulu8.90.0.19-ca-jdk8.0.472-linux_x64.tar.gz /tmp/
RUN cd /tmp && \
    tar -xzf zulu8.90.0.19-ca-jdk8.0.472-linux_x64.tar.gz && \
    mv zulu8.90.0.19-ca-jdk8.0.472-linux_x64 /opt/java && \
    rm -f zulu8.90.0.19-ca-jdk8.0.472-linux_x64.tar.gz

# Hadoop 설치
COPY hadoop-3.1.1.tar.gz /tmp/
RUN cd /tmp && \
    tar -xzf hadoop-3.1.1.tar.gz && \
    mv hadoop-3.1.1 /opt/hadoop && \
    rm -f hadoop-3.1.1.tar.gz

# Hive 설치
COPY apache-hive-3.1.3-bin.tar.gz /tmp/
RUN cd /tmp && \
    tar -xzf apache-hive-3.1.3-bin.tar.gz && \
    mv apache-hive-3.1.3-bin /opt/hive && \
    rm -f apache-hive-3.1.3-bin.tar.gz && \
    chmod +x /opt/hive/bin/*

# HBase 설치 (JAR 파일만 필요)
COPY hbase-2.4.17-bin.tar.gz /tmp/
RUN cd /tmp && \
    tar -xzf hbase-2.4.17-bin.tar.gz && \
    mkdir -p /opt/hbase && \
    cp -r hbase-2.4.17/lib /opt/hbase/ && \
    rm -rf hbase-2.4.17 hbase-2.4.17-bin.tar.gz

# HBase JAR 파일들을 Hive lib에 복사
RUN cp /opt/hbase/lib/hbase-client-*.jar /opt/hive/lib/ && \
    cp /opt/hbase/lib/hbase-common-*.jar /opt/hive/lib/ && \
    cp /opt/hbase/lib/hbase-protocol-*.jar /opt/hive/lib/ && \
    cp /opt/hbase/lib/hbase-server-*.jar /opt/hive/lib/ && \
    cp /opt/hbase/lib/hbase-hadoop-compat-*.jar /opt/hive/lib/ && \
    cp /opt/hbase/lib/hbase-hadoop2-compat-*.jar /opt/hive/lib/ && \
    cp /opt/hbase/lib/htrace-core4-*.jar /opt/hive/lib/ 2>/dev/null || \
    cp /opt/hbase/lib/htrace-core-*.jar /opt/hive/lib/ 2>/dev/null || true && \
    cp /opt/hbase/lib/metrics-core-*.jar /opt/hive/lib/ 2>/dev/null || true
# 환경변수 설정
ENV JAVA_HOME=/opt/java
ENV HADOOP_HOME=/opt/hadoop
ENV HIVE_HOME=/opt/hive
ENV HBASE_HOME=/opt/hbase
ENV HADOOP_CLASSPATH=$HADOOP_HOME/share/hadoop/common/lib/*:$HADOOP_HOME/share/hadoop/common/*:$HADOOP_HOME/share/hadoop/hdfs/*:$HADOOP_HOME/share/hadoop/hdfs/lib/*:$HADOOP_HOME/share/hadoop/mapreduce/*:$HADOOP_HOME/share/hadoop/yarn/*
ENV PATH=$PATH:$JAVA_HOME/bin:$HADOOP_HOME/bin:$HIVE_HOME/bin

# Hive 설정 디렉토리 및 데이터 디렉토리 생성
RUN mkdir -p /opt/hive/logs && \
    mkdir -p /data/hive/warehouse && \
    mkdir -p /opt/hive/conf && \
    mkdir -p /tmp/hive

RUN mkdir -p /opt/hive/libjars

# Hadoop 설정 파일 생성 (Hive가 사용)
RUN cat > /opt/hadoop/etc/hadoop/core-site.xml << 'EOF'
<?xml version="1.0"?>
<configuration>
    <property>
        <name>fs.defaultFS</name>
        <value>file:///</value>
    </property>
    
    <property>
        <name>hadoop.tmp.dir</name>
        <value>/tmp/hadoop</value>
    </property>
</configuration>
EOF

# 시작 스크립트 복사
COPY hive_conf/start-hive.sh /usr/local/bin/start-hive.sh
RUN chmod +x /usr/local/bin/start-hive.sh

# Java, Hadoop, Hive 버전 확인
RUN java -version && \
    /opt/hadoop/bin/hadoop version && \
    /opt/hive/bin/hive --version 2>/dev/null || echo "Hive 3.1.3 installed"

# HBase JAR 파일 확인
RUN echo "=== HBase JAR files in Hive lib ===" && \
    ls -lh /opt/hive/lib/hbase-*.jar 2>/dev/null || echo "No HBase JARs found"
WORKDIR /opt/hive

# HiveServer2 포트
EXPOSE 10000 10002

CMD ["/usr/local/bin/start-hive.sh"]