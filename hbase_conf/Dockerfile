FROM ubuntu:22.04

# 메타데이터
LABEL maintainer="your-email@example.com"
LABEL description="HBase 2.4.17 with Hadoop 3.1.1"

# 환경변수 설정
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Seoul

# 필수 패키지 설치 (apt-get을 하나로 묶음)
RUN apt-get update && \
    apt-get install -y \
        wget \
        curl \
        tar \
        gzip \
        procps \
        net-tools \
        netcat-openbsd \
        python3 \
        vim \
        nano \
        iputils-ping \
        telnet \
        ca-certificates \
        openssh-client \
        sudo && \
    apt-get autoremove -y && \
    apt-get autoclean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Java 설치 (루트 디렉토리에서 복사)
COPY zulu8.90.0.19-ca-jdk8.0.472-linux_x64.tar.gz /tmp/
RUN cd /tmp && \
    tar -xzf zulu8.90.0.19-ca-jdk8.0.472-linux_x64.tar.gz && \
    mv zulu8.90.0.19-ca-jdk8.0.472-linux_x64 /opt/java && \
    rm -f zulu8.90.0.19-ca-jdk8.0.472-linux_x64.tar.gz

# Hadoop 설치 (루트 디렉토리에서 복사)
COPY hadoop-3.1.1.tar.gz /tmp/
RUN cd /tmp && \
    tar -xzf hadoop-3.1.1.tar.gz && \
    mv hadoop-3.1.1 /opt/hadoop && \
    rm -f hadoop-3.1.1.tar.gz

# HBase 설치 (루트 디렉토리에서 복사)
COPY hbase-2.4.17-bin.tar.gz /tmp/
RUN cd /tmp && \
    tar -xzf hbase-2.4.17-bin.tar.gz && \
    mv hbase-2.4.17 /opt/hbase && \
    rm -f hbase-2.4.17-bin.tar.gz && \
    chmod +x /opt/hbase/bin/*

# 환경변수 설정
ENV JAVA_HOME=/opt/java
ENV HADOOP_HOME=/opt/hadoop
ENV HBASE_HOME=/opt/hbase
ENV PATH=$PATH:$JAVA_HOME/bin:$HADOOP_HOME/bin:$HBASE_HOME/bin

# HBase 설정 디렉토리 생성
RUN mkdir -p /opt/hbase/logs && \
    mkdir -p /data/hbase && \
    mkdir -p /data/zookeeper

# Java Home 설정 추가
RUN echo "export JAVA_HOME=/opt/java" >> /opt/hbase/conf/hbase-env.sh && \
    echo "export HBASE_MANAGES_ZK=true" >> /opt/hbase/conf/hbase-env.sh && \
    echo "export HBASE_LOG_DIR=/opt/hbase/logs" >> /opt/hbase/conf/hbase-env.sh

# HBase 설정 파일 복사 (hbase_conf 디렉토리에서)
COPY hbase_conf/hbase-site.xml /opt/hbase/conf/hbase-site.xml

# 시작 스크립트 복사 (hbase_conf 디렉토리에서)
COPY hbase_conf/start-hbase.sh /usr/local/bin/start-hbase.sh
RUN chmod +x /usr/local/bin/start-hbase.sh

# Java 및 HBase 버전 확인
RUN java -version && \
    /opt/hbase/bin/hbase version

WORKDIR /opt/hbase

# HBase Master 포트
EXPOSE 16000 16010 16020 16030 2181 2888 3888

CMD ["/usr/local/bin/start-hbase.sh"]
