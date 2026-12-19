-- 26/11/30 ~ 26/12/04 테이블 제약조건 학습
-- 참고: 나혼자 SQL 분석

---- 제약조건(constraint)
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


--- 4. CHECK : 입력되는 데이터 값에 대한 조건을 지정함.
DROP TABELE IF EXISTS buy, member;

CREATE TABLE member
( mem_id CHAR(8) NOT NULL PRIMARY KEY,
  mem_name VARCHAR(10) NOT NULL,    
  height   TINYINT UNSIGNED NULL CHECK(height >= 150), 
  phone1 CHAR(4) NULL, phone2 CHAR(4) NULL);


-- CHECK 제약조건 위반으로 입력 안됨.
-- 결과: Check constraint 'member_chk_1' is violated.
INSERT INTO member VALUES('BLK', '블랙핑크', 160, '0101', '1111');
INSERT INTO member VALUES('PINK', '핑크팬더', 140, '0102', '2222'); 


-- 위 결과를 해결하기 위해 ALTER TABLE로 CHECK 제약조건 추가함.
ALTER TABLE member
    ADD CONSTRAINT chk_height CHECK(height >= 150);

ALTER TABLE member
    ADD CONSTRAINT chk_phone CHECK(phone1 IN('02','031','032','054','055','061'));


-- CHECK 제약조건 위반으로 입력 안됨.
-- 결과: Check constraint 'member_chk_1' is violated.
INSERT INTO member VALUES('TWC', '트와이스', 160, '031', '3333');
INSERT INTO member VALUES('BTS', '방탄소년단', 170, '032', '4444');


--- 5. 기본값 정의
-- 정의: 컬럼 입력된 값이 없을 경우 기본값으로 입력되도록 설정함.
DROP TABELE IF EXISTS buy, member;

CREATE TABLE member
( mem_id   CHAR(8) NOT NULL PRIMARY KEY,
  mem_name VARCHAR(10) NOT NULL,    
  height   TINYINT UNSIGNED NULL DEFAULT 160, -- height 컬럼에 값이 없으면 160으로 입력됨.
  phone1   CHAR(3) NULL);


-- ALTER TABLE 구문으로 phone1 컬럼에 값이 없으면 010으로 입력됨.
ALTER TABLE member
    ALTER COLUMN Phone1 SET DEFAULT '010'; 

INSERT INTO member VALUES('RED','레드벨벳', 161, '054');
INSERT INTO member VALUES('SPC','우주소녀', default, default); 
SELECT * FROM member;


--- 6. NOT NULL : NULL 값 입력 제한
--- 정의: 컬럼 입력된 값이 없을 경우 NULL 값 입력 제한함.
--  널값은 아무것도 없다는 의미임.
-- 허용하지 않으려면 NOT NULL 제약조건을 설정함.