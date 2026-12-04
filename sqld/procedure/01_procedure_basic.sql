--26/12/03 SQL Procedure(저장 프로시저)
-- 참고: 나혼자 SQL 분석
-- 환경: MySQL

-- stored procedure(저장 프로시저)
-- 정의 : MySQL에서 제공하는 프로그래밍 기능임.
-- 특징 1) SQL문 쿼리문의 집합.
--     2) 어떤 동작을 일괄 처리하기 위한 용도로 사용함.
--     3) 필요할 시 호출해 실행 기능.(코드의 재사용성을 높여줌)


USE market_db;

--- 저장 프로시저 생성

-- 기존에 동일 이름 프로시저 존재 시 삭제함.(단 user_proc 없다면 그냥 넘어감).
DROP PROCEDURE IF EXISTS get_user_proc;

-- DELIMITER $$ ~ END $$ : 저장 프로시저 시작과 끝 구분으로 사용함.
-- 구분자  ##, %%, $$, &&, // 치환 가능함. 
DELIMITER $$
CREATE PROCEDURE get_user_proc()  -- 프로시저 이름 지정
BEGIN
    SELECT * FROM member;
END $$
DELIMITER ;

call get_user_proc(); -- 저장 프로시저 호출, 결국 select문이 실행됨.


--- 스토어 프로시저 삭제
DROP PROCEDURE IF EXISTS get_user_proc;


-- 스토어 프로시저 예제로 1개 입력 매개 변수 순서 알아보기
DROP PROCEDURE IF EXISTS get_user_proc2;
DELIMITER $$

--2. IN: 입력 파라미터 사용/ userName을 매개변수에 대입함.
CREATE PROCEDURE get_user_proc2(IN userName VARCHAR(10))  

BEGIN
    -- 3. 입력 매개변수에 대한 조회 수행함.
    SELECT * FROM member WHERE mem_name = userName;
END $$
DELIMITER ;

--1. 저장 프로시저 호출, 결국 select문 실행됨.
--입력 파라미터(입력 매개변수)에 '에이핑크'를 넣어 호출함.
CALL get_user_proc2('에이핑크'); 


--- 스토어 프로시저 예제로 2개 입력 매개 변수 순서 알아보기
DROP PROCEDURE IF EXISTS get_user_proc3;
DELIMITER $$

-- 2. 입력 매개변수 2개 한꺼번에 작성하여 매개변수에 대입함.
CREATE PROCEDURE get_user_proc3
    (IN userNumber INT, 
    IN userHeight INT)
BEGIN
    -- 3. 입력 매개변수에 대한 조회 수행함.
    SELECT * FROM member 
    WHERE mem_number > useNumber AND height > userHeight;
END $$

DELIMITER ;

--1.  입력 매개변수 2개를 넣어 호출함.
CALL get_user_proc3(1, 160); 


--- id 최댓값 알아내는 출력 매개변수 프로시저 예제 활용
-- 입력 매개변수: 스토어드 프로시저에 값을 전달함, IN 앞에 붙임.
-- 출력 매개변수: 스토어드 프로시저에 서 값을 전달받음, OUT 앞에 붙임.
DROP PROCEDURE IF EXISTS get_user_proc3;

DELIMITER $$
CREATE PROCEDURE get_user_proc3
    (IN txtValue INT, 
    OUT outValue INT)  
BEGIN
    INSERT INTO noTable VALUES(NULL, txtValue);
    SELECT MAX(id) INTO outValue FROM noTable;
END $$
DELIMITER ;


-- 테이블 생성
CREATE TABLE IF NOT EXISTS noTable
(
    id INT AUTO_INCREMENT PRIMARY KEY, -- 자동 증가하는 기본키 ID 지정
    txtValue INT NOT NULL              -- NOT NULL 제약조건으로 txtValue 컬럼 지정
);


CALL get_user_proc3(100, @outValue);
SELECT CONCAT('입력 ID 값 ===> ', @outValue);


--- SQL 프로그래밍 활용
DROP PROCEDURE IF EXISTS get_user_proc4;
DELIMITER $$
CREATE PROCEDURE get_user_proc4 (
    IN memName VARCHAR(10) )
BEGIN
    DECLARE debutYear INT; -- 매개변수 저장할 지역변수 선언
    SELECT YEAR(debut_date) INTO debutYear FROM member 
        WHERE mem_name = memName;
    IF(debutYear >= 2015) THEN
        SELECT '신인 가수입니다. 화이팅 하세요 !'AS '메시지';
    ELSE
        SELECT '경력직 가수입니다. 그동안 수고하셨습니다!'AS '메시지';
    END IF;
END $$  
DELIMITER ;

CALL get_user_proc4('오마이걸');


--- 동적 SQL문 작성 예제
-- 동적 SQL문 작성은 PREPARE, EXECUTE, DEALLOCATE PREPARE 구문을 사용함.
-- 동적 SQL문은 다이나믹하게 SQL문을 작성하여 실행하는 기능임.
DROP PROCEDURE IF EXISTS get_user_proc5;
DELIMITER $$
CREATE PROCEDURE get_user_proc5 (
    IN memName VARCHAR(10) )
BEGIN
    --SELECT문으로 넘겨받은 문자열(member)로 조회 수행함.
    SET @sqlQuery = CONCAT('SELECT * FROM ', tableName);
    -- SELECT 문자열 준비 후 실행함
    PREPARE myQuery FROM @sqlQuery;
    EXECUTE myQuery;     
    -- 사용한 쿼리 해제
    DEALLOCATE PREPARE myQuery;  
END $$
DELIMITER ;

call dynamic_sql_proc('member');