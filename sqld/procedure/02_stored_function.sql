-- 2026/12/05 스토어드 함수 학습 

----스토어드 함수
-- 사용자가 직접 만들어서 사용하는 함수

-- 특징
-- RETURN문 단 하나의 값을 반환해야 함.
-- 스토어드 함수의 매개변수느 모두 입력 매개변수로 IN 붙이지 않음.
-- 프로시저는 CALL로 호출하지만, 스토어드 함수는 SELECT문에서 호출함.
-- 프로시저 안에서는 SELECT문을 사용할 수 있지만, 스토어드 함수 안에서는 SELECT문을 사용할 수 없음.
-- 프로시저는 문자, 숫자 등 계산 다양한 용도, 스토어드 함수는 하나의 값 반환 시 사용함.

DELIMITER $$
CREATE FUNCTION stored_func1
RETURNS INT    -- 반환값 데이터 형식 지정함.
BEGIN
    DECLARE result INT;
    SET result = 1 + 1;
    RETURN result;
END $$  
DELIMITER ;
SELECT stored_func1(); 


---스토어드 함수 사용

-- 스토어드 함수 생성 시 필요함.
SET GLOBAL log_bin_trust_function_creators = 1; 

USE market_db;

DROP FUNCTION IF EXISTS stored_sumFunc1;
DELIMITER $$
CREATE FUNCTION stored_sumFunc1(num1 INT, num2 INT)  --2개 정수형 입력 매개변수 전달받음.
    RETURNS INT     -- 정수형 데이터 지정.
BEGIN
    RETURN num1 + num2;    -- RETURN문 정수형 결과 반환함.
END $$
DELIMITER ;

-- SELECT문 스토어드 함수 호출함. 100+200=300 반환됨.
SELECT stored_sumFunc1(100, 200) AS '합계'; 


--- 스토어드 함수 예제(데뷔연도 활동 기간 출력 함수)
DROP FUNCTION IF EXISTS stored_calcYearFunc2;
DELIMITER $$
CREATE FUNCTION stored_calcYearFunc(dYear INT)  
    RETURNS INT
BEGIN
    DECLARE runYear INT;
    -- 현재 연도에서 입력 매개변수 dYear를 빼서 runYear에 대입함.
    SET runYear = YEAR(CURDATE()) - dYear;
    RETURN runYear;
END $$
DELIMITER ;

SELECT stored_calcYearFunc(2015) AS '활동 기간';
SELECT stored_calcYearFunc(2007) INTO @debut2007;  -- 변수 @debut2007에 2007년 데뷔 연도 대입함.
SELECT stored_calcYearFunc(2013) INTO @debut2013;  -- 변수 @debut2013에 2013년 데뷔 연도 대입함.
SELECT @debut20007-@debut2013 AS '2007년과 2013년 데뷔 그룹 활동 기간 차이';