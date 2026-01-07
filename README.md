# Impala + HBase + Hive 통합 환경 구축 가이드

Apache Impala, HBase, Hive를 Docker Compose로 통합 구성하여 빅데이터 분석 환경을 구축하는 가이드입니다.

## 📋 목차
1. [아키텍처 개요](#아키텍처-개요)
2. [필수 파일 다운로드](#필수-파일-다운로드)
3. [디렉토리 구조](#디렉토리-구조)
4. [설치 및 실행](#설치-및-실행)
5. [서비스 접속 정보](#서비스-접속-정보)
6. [테스트 가이드](#테스트-가이드)
7. [DBeaver 연동](#dbeaver-연동)
8. [문제 해결](#문제-해결)

---

## 🏗️ 아키텍처 개요

```
┌─────────────┐
│   Impala    │ ← 빠른 SQL 쿼리 엔진
└──────┬──────┘
       │
┌──────┴──────┐
│    Hive     │ ← SQL on Hadoop (HiveServer2)
└──────┬──────┘
       │
┌──────┴──────┐
│     HMS     │ ← Hive Metastore (메타데이터 관리)
└──────┬──────┘
       │
┌──────┴──────┐
│    HBase    │ ← NoSQL 데이터베이스
└─────────────┘
```

### 구성 요소
- **HBase 2.4.17**: NoSQL 컬럼 패밀리 데이터베이스
- **Hive 3.1.3**: SQL on Hadoop, HiveServer2
- **HMS (Hive Metastore)**: Impala와 Hive가 공유하는 메타데이터 저장소
- **Impala 4.0.0**: 초고속 SQL 쿼리 엔진 (Catalogd, Statestored, Impalad)
- **Hadoop 3.1.1**: 분산 파일 시스템 및 라이브러리
- **Java (Zulu OpenJDK 8)**: JVM 런타임

---

## 📦 필수 파일 다운로드

### 1. Java (Zulu OpenJDK 8)
```bash
# 다운로드 URL
https://www.azul.com/core-post-download/?endpoint=zulu&uuid=ac4153eb-2409-426d-8260-e0c822e9552e

# 파일명
zulu8.90.0.19-ca-jdk8.0.472-linux_x64.tar.gz
```

### 2. Hadoop 3.1.1
```bash
# 다운로드 URL
https://archive.apache.org/dist/hadoop/common/hadoop-3.1.1/hadoop-3.1.1.tar.gz

# 또는
https://hadoop.apache.org/release/3.1.1.html

# 파일명
hadoop-3.1.1.tar.gz
```

### 3. HBase 2.4.17
```bash
# 다운로드 URL
https://archive.apache.org/dist/hbase/2.4.17/hbase-2.4.17-bin.tar.gz

# 파일명
hbase-2.4.17-bin.tar.gz
```

### 4. Hive 3.1.3
```bash
# 다운로드 URL
https://archive.apache.org/dist/hive/hive-3.1.3/apache-hive-3.1.3-bin.tar.gz

# 파일명
apache-hive-3.1.3-bin.tar.gz
```

### 다운로드 후 파일 배치
모든 tar.gz 파일을 **프로젝트 루트 디렉토리**에 배치하세요:
```
impala/
├── zulu8.90.0.19-ca-jdk8.0.472-linux_x64.tar.gz
├── hadoop-3.1.1.tar.gz
├── hbase-2.4.17-bin.tar.gz
├── apache-hive-3.1.3-bin.tar.gz
└── start.yml
```

---

## 📁 디렉토리 구조

```
impala/
├── GUIDE.md                                     # 이 파일
├── start.yml                                    # Docker Compose 설정
├── zulu8.90.0.19-ca-jdk8.0.472-linux_x64.tar.gz
├── hadoop-3.1.1.tar.gz
├── hbase-2.4.17-bin.tar.gz
├── apache-hive-3.1.3-bin.tar.gz
├── hbase_conf/
│   ├── Dockerfile
│   └── hbase-site.xml
├── hive_conf/
│   ├── Dockerfile
│   ├── hive-site.xml
│   ├── hbase-site.xml
│   └── start-hive.sh
└── quickstart_conf/                            # Impala 설정 (기존)
```

---

## 🚀 설치 및 실행

### 1. Docker 네트워크 생성
```powershell
docker network create quickstart-network
```

### 2. 이미지 빌드
```powershell
# HBase 이미지 빌드
docker-compose -f start.yml build hbase

# Hive 이미지 빌드
docker-compose -f start.yml build hive
```

### 3. 서비스 시작
```powershell
# 전체 서비스 시작 (백그라운드)
docker-compose -f start.yml up -d

# 또는 로그 확인하며 시작
docker-compose -f start.yml up
```

### 4. 서비스 상태 확인
```powershell
# 컨테이너 상태 확인
docker-compose -f start.yml ps

# 로그 확인
docker logs quickstart-hbase
docker logs quickstart-hive
docker logs quickstart-hive-metastore
```

### 5. 서비스 중지
```powershell
# 서비스 중지 (데이터 유지)
docker-compose -f start.yml stop

# 서비스 중지 및 삭제 (데이터 유지)
docker-compose -f start.yml down

# 서비스 및 볼륨 전체 삭제 (데이터 삭제)
docker-compose -f start.yml down -v
```

---

## 🌐 서비스 접속 정보

| 서비스 | 용도 | 접속 URL | 포트 |
|--------|------|----------|------|
| **HBase Master Web UI** | HBase 관리 콘솔 | http://localhost:16010 | 16010 |
| **HBase Master RPC** | HBase 클라이언트 연결 | localhost:16000 | 16000 |
| **HBase RegionServer** | RegionServer 웹 UI | http://localhost:16030 | 16030 |
| **ZooKeeper** | 분산 코디네이션 | localhost:2181 | 2181 |
| **HiveServer2 Web UI** | Hive 관리 콘솔 | http://localhost:10002 | 10002 |
| **HiveServer2 Thrift** | Hive JDBC/ODBC 연결 | localhost:10000 | 10000 |
| **HMS (Metastore)** | 메타스토어 Thrift | localhost:9083 | 9083 |
| **Impala Daemon Web UI** | Impala 쿼리 정보 | http://localhost:25000 | 25000 |
| **Impala Daemon (Beeswax)** | Impala 연결 (deprecated) | localhost:21000 | 21000 |
| **Impala Daemon (HS2)** | Impala JDBC/ODBC 연결 | localhost:21050 | 21050 |
| **Impala Catalog Web UI** | Catalog 관리 콘솔 | http://localhost:25020 | 25020 |
| **Impala StateStore Web UI** | StateStore 모니터링 | http://localhost:25010 | 25010 |

---

## 🧪 테스트 가이드

### 1. HBase 테스트

#### HBase Shell 접속
```powershell
docker exec -it quickstart-hbase hbase shell
```

#### 테이블 생성 및 데이터 입력
```ruby
# 테이블 생성
create 'employees', 'personal', 'professional'

# 데이터 입력
put 'employees', 'row1', 'personal:name', 'John Doe'
put 'employees', 'row1', 'personal:age', '30'
put 'employees', 'row1', 'professional:department', 'Engineering'
put 'employees', 'row1', 'professional:salary', '75000'

put 'employees', 'row2', 'personal:name', 'Jane Smith'
put 'employees', 'row2', 'personal:age', '28'
put 'employees', 'row2', 'professional:department', 'Marketing'
put 'employees', 'row2', 'professional:salary', '68000'

put 'employees', 'row3', 'personal:name', 'Bob Johnson'
put 'employees', 'row3', 'personal:age', '35'
put 'employees', 'row3', 'professional:department', 'Sales'
put 'employees', 'row3', 'professional:salary', '82000'

# 데이터 확인
scan 'employees'
get 'employees', 'row1'

# 테이블 목록
list

# 종료
exit
```

#### HBase 상태 확인
```powershell
docker exec -it quickstart-hbase hbase version
docker exec -it quickstart-hbase hbase hbck
```

---

### 2. Hive 테스트

#### Beeline 접속 (Hive CLI)
```powershell
docker exec -it quickstart-hive beeline -u jdbc:hive2://localhost:10000
```

#### HBase 외부 테이블 생성
```sql
-- HBase 테이블을 Hive 외부 테이블로 매핑
CREATE EXTERNAL TABLE hive_employees (
  rowkey STRING,
  name STRING,
  age INT,
  department STRING,
  salary BIGINT
)
STORED BY 'org.apache.hadoop.hive.hbase.HBaseStorageHandler'
WITH SERDEPROPERTIES (
  "hbase.columns.mapping" = ":key,personal:name,personal:age,professional:department,professional:salary"
)
TBLPROPERTIES (
  "hbase.table.name" = "employees",
  "hbase.zookeeper.quorum" = "hbase:2181"
);

-- 데이터 조회
SELECT * FROM hive_employees;

-- 집계 쿼리
SELECT department, AVG(salary) as avg_salary 
FROM hive_employees 
GROUP BY department;

-- 필터링 쿼리
SELECT name, age, salary 
FROM hive_employees 
WHERE age > 30;

-- 테이블 목록
SHOW TABLES;

-- 테이블 스키마 확인
DESCRIBE FORMATTED hive_employees;

-- 종료
!quit
```

#### Hive 내부 테이블 생성 (선택사항)
```sql
-- 일반 Hive 테이블 생성
CREATE TABLE departments (
  dept_id INT,
  dept_name STRING,
  location STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;

-- 데이터 삽입
INSERT INTO departments VALUES 
  (1, 'Engineering', 'Seoul'),
  (2, 'Marketing', 'Busan'),
  (3, 'Sales', 'Incheon');

-- 조회
SELECT * FROM departments;
```

---

### 3. Impala 테스트

#### Impala Shell 접속
```powershell
docker exec -it impalad-1 impala-shell
```

#### Hive 메타스토어 갱신 및 조회
```sql
-- 메타데이터 갱신 (Hive에서 생성한 테이블 인식)
INVALIDATE METADATA;

-- 또는 특정 테이블만 갱신
REFRESH hive_employees;

-- 데이터베이스 목록
SHOW DATABASES;

-- 테이블 목록
SHOW TABLES;

-- HBase 매핑 테이블 조회
SELECT * FROM hive_employees;

-- 집계 쿼리 (Impala는 Hive보다 빠름)
SELECT department, COUNT(*) as cnt, AVG(salary) as avg_sal
FROM hive_employees
GROUP BY department
ORDER BY avg_sal DESC;

-- 조인 쿼리 (departments 테이블이 있는 경우)
SELECT e.name, e.salary, d.dept_name, d.location
FROM hive_employees e
JOIN departments d ON e.department = d.dept_name;

-- 테이블 상세 정보
DESCRIBE FORMATTED hive_employees;

-- 쿼리 프로파일 (성능 분석)
PROFILE;

-- 종료
quit;
```

#### Impala 쿼리 성능 비교
```sql
-- Impala에서 실행 (빠름)
SELECT department, AVG(salary) FROM hive_employees GROUP BY department;

-- 동일 쿼리를 Hive에서 실행 (MapReduce 사용, 느림)
-- Beeline에서: SELECT department, AVG(salary) FROM hive_employees GROUP BY department;
```

---

## 🔗 DBeaver 연동

### 1. Hive 연결

#### JDBC 드라이버 다운로드
```
https://dbschema.com/jdbc-driver/impala.html
또는
https://www.cloudera.com/downloads/connectors/hive/jdbc.html
```

#### DBeaver 연결 설정
1. **새 연결** → **Apache Hive**
2. **연결 정보 입력:**
   - **Host**: `localhost`
   - **Port**: `10000`
   - **Database**: `default`
   - **Username**: `hive` (또는 비워두기)
   - **Password**: 비워두기
   - **JDBC URL**: `jdbc:hive2://localhost:10000/default`

3. **드라이버 속성 (선택사항):**
   ```
   auth=noSasl
   ```

4. **연결 테스트** → **완료**

#### Hive 쿼리 실행
```sql
-- 테이블 목록
SHOW TABLES;

-- 데이터 조회
SELECT * FROM hive_employees;
```

---

### 2. Impala 연결

#### JDBC 드라이버 다운로드
Hive와 동일한 드라이버 사용 가능 (Cloudera JDBC Driver)

#### DBeaver 연결 설정
1. **새 연결** → **Apache Impala** (또는 Generic JDBC)
2. **연결 정보 입력:**
   - **Host**: `localhost`
   - **Port**: `21050` (HS2 포트)
   - **Database**: `default`
   - **Username**: `impala` (또는 비워두기)
   - **JDBC URL**: `jdbc:hive2://localhost:21050/default;auth=noSasl`

3. **연결 테스트** → **완료**

#### Impala 쿼리 실행
```sql
-- 메타데이터 갱신
INVALIDATE METADATA;

-- 테이블 목록
SHOW TABLES;

-- 데이터 조회
SELECT * FROM hive_employees;
```

---

### 3. HBase 연결 (선택사항)

HBase는 직접적인 SQL 지원이 없지만, Phoenix를 사용하거나 Hive/Impala를 통해 접근 가능합니다.

#### Phoenix 없이 HBase 데이터 접근
- **방법 1**: Hive 외부 테이블 사용 (위에서 설명)
- **방법 2**: Impala에서 Hive 외부 테이블 조회
- **방법 3**: HBase Shell 직접 사용

---

## 🛠️ 문제 해결

### 1. 컨테이너가 시작되지 않을 때
```powershell
# 로그 확인
docker logs quickstart-hbase
docker logs quickstart-hive

# 컨테이너 재시작
docker-compose -f start.yml restart hbase
docker-compose -f start.yml restart hive
```

### 2. HBase 연결 실패
```powershell
# HBase 상태 확인
docker exec -it quickstart-hbase hbase hbck

# ZooKeeper 연결 확인
docker exec -it quickstart-hbase nc -zv localhost 2181

# HBase Master 상태 확인
curl http://localhost:16010
```

### 3. Hive에서 HMS 연결 실패
```powershell
# HMS 상태 확인
docker logs quickstart-hive-metastore

# Metastore 포트 확인
docker exec -it quickstart-hive-metastore nc -zv localhost 9083

# Hive에서 HMS 연결 테스트
docker exec -it quickstart-hive nc -zv quickstart-hive-metastore 9083
```

### 4. Impala에서 HBase 테이블이 보이지 않을 때
```sql
-- Impala Shell에서 실행
INVALIDATE METADATA;
REFRESH hive_employees;
SHOW TABLES;
```

### 5. "Table not found" 에러
```sql
-- Hive에서 테이블 생성 확인
SHOW TABLES;
DESCRIBE hive_employees;

-- Impala에서 메타데이터 갱신
INVALIDATE METADATA;
```

### 6. HBase 테이블 매핑 실패
```powershell
# HBase Shell에서 테이블 확인
docker exec -it quickstart-hbase hbase shell
> list
> describe 'employees'
> scan 'employees'
```

### 7. 포트 충돌
```powershell
# 포트 사용 중인 프로세스 확인 (Windows)
netstat -ano | findstr :10000
netstat -ano | findstr :16010

# 프로세스 종료 또는 start.yml에서 포트 변경
```

### 8. 볼륨 권한 문제
```powershell
# 볼륨 삭제 후 재생성
docker-compose -f start.yml down -v
docker-compose -f start.yml up -d
```

---

## 📊 성능 비교 (Hive vs Impala)

| 특징 | Hive | Impala |
|------|------|--------|
| **쿼리 속도** | 느림 (MapReduce/Tez) | 매우 빠름 (MPP) |
| **복잡한 ETL** | 우수 | 보통 |
| **대규모 배치** | 우수 | 보통 |
| **대화형 쿼리** | 부적합 | 최적화됨 |
| **메모리 사용** | 낮음 | 높음 |
| **HBase 통합** | 지원 | 지원 (Hive 테이블 통해) |

**권장 사용 사례:**
- **Hive**: 대규모 배치 처리, 복잡한 ETL 작업
- **Impala**: 실시간 분석, 대화형 쿼리, BI 도구 연동

---

## 🔄 데이터 흐름 예제

```
1. HBase에 데이터 저장
   → hbase shell: put 'employees', 'row1', 'personal:name', 'John'

2. Hive 외부 테이블로 매핑
   → CREATE EXTERNAL TABLE ... STORED BY 'HBaseStorageHandler'

3. Hive에서 데이터 조회/변환
   → SELECT * FROM hive_employees

4. Impala에서 빠른 분석
   → INVALIDATE METADATA
   → SELECT department, AVG(salary) FROM hive_employees GROUP BY department

5. DBeaver에서 시각화
   → Impala 연결 → 쿼리 실행 → 결과 시각화
```

---

## 📚 참고 자료

- **Apache HBase**: https://hbase.apache.org/
- **Apache Hive**: https://hive.apache.org/
- **Apache Impala**: https://impala.apache.org/
- **Apache Hadoop**: https://hadoop.apache.org/
- **DBeaver**: https://dbeaver.io/

---

## 📝 라이센스

이 프로젝트는 학습 및 개발 목적으로 제공됩니다.

---

## 🤝 기여

이슈 및 개선 사항은 GitHub Issues를 통해 제안해주세요.

---

**작성일**: 2026-01-07
**버전**: 1.0.0
