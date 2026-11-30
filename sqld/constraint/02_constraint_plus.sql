-- 26/11/30 테이블 제약조건

-- 제약조건(constraint)
-- 테이블 생성 시 견고하게 만드는 것은 제약조건이다.
-- 제약조건은 기본키, 외래키가 대표적임.
-- 제약조건은 "데이터 무결성(데이터 결함x)" 지키기 위해 제한하는 조건.

---- MySQL 대표적 제약 조건
--- 1. PRIMARY KEY(기본키) : 데이터 구분 식별자
--   -1) 기본 키 입력 값은 중복 X, NULL 값 입력 
--   -2) 기본 키 생성한 것은 자동 클러스트형 인덱스 생성함.
--    3) 하나의 테이블은 기본 키 1개만 지정 가능함.

USE naver_db;
DROP TABE IF EXISTS buy, member;

-- CREATE TABLE PRIMARY KEY 제약조건
-- mem_id 컬럼에 PRIMARY KEY 지정함.
CREATE TABLE member
( mem_id CHAR(8) NOT NULL PRIMARY KEY,
  mem_name VARCHAR(10) NOT NULL,    
  height   TINYINT UNSIGNED NULL);

-- 마지막 행에 PRIMARY KEY(mem_id) 추가함.
CREATE TABLE member
( mem_id CHAR(8) NOT NULL,
  mem_name VARCHAR(10) NOT NULL,    
  height   TINYINT UNSIGNED NULL
  PRIMARY KEY (mem_id));

-- 테이블 정보 확인
-- Key 컬럼에 mem_id가 PRI로 표시됨 (PRI: PRIMARY KEY)
DESCRIBE member;

--- 2. FOREIGN KEY : 두 테이블 사이 관계 연결로 데이터 무결성 보장함.
--  -기준 테이블: 기본 키가 있는 테이블
--  -참조 테이블: 외래 키가 있는 테이블

-- CREATE TABLE로 설정하는 외래키 제약조건
DROP TABELE IF EXISTS buy, member;

-- 기준 테이블
CREATE TABLE member
( mem_id CHAR(8) NOT NULL PRIMARY KEY,
  mem_name VARCHAR(10) NOT NULL,    
  height   TINYINT UNSIGNED NULL);

-- 참조 테이블
CREATE TABLE buy
( num     INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
  mem_id  CHAR(8) NOT NULL  
  prod name CHAR(6) NOT NULL
  FOREIGN KEY(mem_id) REFERENCES member(mem_id)
);

--ALTER TABLE에서 설정하는 외래 키 제약 조건

DROP TABLE IF EXISTS buy;

ALTER TABLE buy
    ADD CONSTRAINT
    FOREIGN KEY(mem_id)
    REFERENCES member(mem_id);

-- 추가적으로 ON UPDATE/ON DELETE CASCADE
-- ON UPDATE/ON DELETE CASCADE: 기준 테이블 데이터 삭제 시 참조 데이터도 삭제함.
DROP TABELE IF EXISTS buy;
CREATE TABLE buy
( num     INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
  mem_id  CHAR(8) NOT NULL  
  prod name CHAR(6) NOT NULL);


ALTER TABLE buy
    ADD CONSTRAINT
    FOREIGN KEY(mem_id)
    REFERENCES member(mem_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE;

-- 삽입
INSERT INTO buy VALUES(NULL, 'BLK', '지갑');
-- 수정
UPDATE member SET mem_id = 'PINK' WHERE mem_id = 'BLK';
-- 삭제 
DELETE FROM member WHERE mem_id = 'BLK';

-- 테이블 데이터 전체 조회
SELECT * FROM buy;

--- 3. UNIQUE : 고유 키 제약조건,중복되지 않는 열 지정
DROP TABELE IF EXISTS buy, member;

-- NULL 값은 여러개가 입력되어도 상관없음.
-- NULL 값은 PRIMARY KEY와 달리 여러개 설정 가능함.
CREATE TABLE member
( mem_id CHAR(8) NOT NULL PRIMARY KEY,
  mem_name VARCHAR(10) NOT NULL,    
  height   TINYINT UNSIGNED NULL,
  email    CHAR(8) NULL UNIQUE); 