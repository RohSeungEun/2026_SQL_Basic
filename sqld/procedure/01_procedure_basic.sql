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