--26/11/29 view 학습
-- 책: 나혼자 sql 분석

-- 뷰(View) : DB 개체 중 하나로 테이블과 밀접하게 연관되어 있음.
-- 뷰는 SELLECT문으로 생성됨, 뷰 접근 시 SELECT 실행 후 화면 결과가 출력됨
-- 뷰는 단순 뷰와 복합 뷰로 나뉜다.
-- 뷰로 사용자마다 테이블 사용자별 권한을 주기에 보안성 강화됨.

USE market_db;

INSERT INTO member (mem_id, mem_name, addr) 
	VALUES ('APN', '우주소녀','경기'), ('BLK', '블랙핑크','경남'),
           ('GRL', '소녀시대','서울'),('ITZ', '잇지','경남'),
           ('MMU', '마마무','전남'),('OMY', '오마이걸','서울'),
           ('RED', '레드벨벳','경북'),('SPC', '우주소녀','서울');
       

-- 일반적 SELECT 문 조회
SELECT mem_id, mem_name, addr FROM member;

--- 1. 뷰 생성 
CREATE VIEW v_member 
	AS 
		SELECT mem_id, mem_name, addr FROM member;

-- 동일 결과 출력
SELECT * FROM v_member;        

--- 2. 필요한 컬럼, 조건식 넣는 SQL 추출 => 뷰 테이블 접근하는 것과 동일함.
SELECT mem_name, addr FROM v_member
	WHERE addr IN ('서울', '경기');
        
--- 3. 뷰는 읽기 전용도 가능하지만 조건 충족 시 테이블 데이터 수정/삭제 가능하다.
-- 뷰 생성
CREATE VIEW v_viewcrudtest1
AS
SELECT B.mem_id 'Member ID', M.member_name 'Member Name',
    B.prod_name "product Name"
        CONCAT(m.Phone1, m.phone2) AS "Office Phone"
    FROM buy B
    INNER JOIN member M
    ON B.mem_id = M.mem__id;

-- 뷰 생성 조회 시 컬럼 ``기호로 묶어서 조회할 것.
SELECT DISTINCT `Member ID`, `Member Name` FROM v_viewcrudtest1;

-- 뷰 수정
ALTER VIEW v_viewcrudtest1
AS
SELECT B.mem_id '회원 아이디 ', M.member_name '회원 이름',
    B.prod_name "제품 이름"
        CONCAT(m.Phone1, m.phone2) AS "회원 연락처"
    FROM buy B
    INNER JOIN member M
    ON B.mem_id = M.mem__id;

SELECT DISTINCT `회원 아이디`, `회원 이름` FROM v_viewcrudtest1;

UPDATE v_member SET addr = '강남' WHERE mem_id = 'BLK';

INSERT INTO v_member(mem_id, mem_name, addr) VALUES ('BTS','방탄소년단','경기');


-- 뷰 삭제
CREATE VIEW v_height_member
AS
    SELECT * FROM member WHERE height >= 167;

SELECT * FROM v_height_member;


DELETE FROM v_height_member WHERE height < 167;


--- 기존 생성한 뷰 정보 확인
-- 1)
CREATE OR REPLACE v_viewcrudtest2
AS
SELECT mem_id, mem_name, addr FROM member;

-- 2) 기존 뷰 정보 확인
-- DESCRIBE를 DESC로 생략 가능함.
DESC v_viewcrudtest2;

-- 3) 뷰 소스 코드 확인
SHOW CREATE VIEW v_viewcrudtest2;


--- 4. 단순한 VIEW 생성
-- CONCAT : 문자열 합치는 함수
CREATE VIEW v_memberbuy
AS
SELECT B.mem_id, M.mem_name, B.prod_name, M.addr,
    CONCAT(M.phone1, M.phone2) '연락처'
        FROM buy B
            INNER JOIN member M
            ON B.mem_id = M.mem_id;

-- 블랙핑크인 구매기록 WHERE 절 사용
SELECT * FROM v_memberbuy WHERE mem_name = '블랙핑크';