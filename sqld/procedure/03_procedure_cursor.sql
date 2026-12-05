-- 26/12/05 스토어 프로시저 + 커서 학습

---- 커서(Cursor)
-- 커서는 한 행씩 처리하는 기능으로 DECLAR 선언하고 내용은 SELECT임.
-- 커서는 행의 끝이 끝날 때까지 반복한다.
-- 커서는 행의 끝 판단 구분으로 변수 endOfRow 선언 => TRUE 값인지 체크하는 방식.
--- 회원의 평균 인원 수 구하는 스토어드 함수 + 커서 사용 예제
use market_db;
DROP PROCEDURE IF EXISTS cursor_proc;
DELIMITER $$
CREATE PROCEDURE cursor_proc()
BEGIN
    -- 1. 변수 정의
    DECLARE memNumber INT;
    DECLARE cnt INT DEFAULT 0;    -- 행의 수 누적값
    DECLARE totalNumber INT DEFAULT 0;   -- 인원 수 누적값
    DECLARE endOfRow BOOLEAN DEFAULT FALSE;

    --2. 커서 선언
    DECLARE memberCursor CURSOR FOR
        SELECT mem_number FROM member;

    --3. 반복조건 선언
    --DECLARE CONTINUE HANDLER : 반복조건 준비 예약어.
    --행이 끝났을 때 endOfRow에 TRUE 대입함.
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET endOfRow = TRUE;

    --4. 커서 열기
    OPEN memberCursor;

    --5. 반복조건
    -- cursor_loop ~ END LOOP: 무한 반복함.
    -- 행의 끝에 다다르면 endOfRow를 TRUE 변경하여 LEAVE(반복문 빠져 나감).
    cursor_loop: LOOP
        -- FETCH: 한 행씩 읽읽어옴(커서에서 현재 행 가져오기)
        FETCH memberCursor INTO memNumber;
        IF endOfRow THEN
            LEAVE cursor_loop;
        END IF;

        SET cnt += 1;
        SET totalNumber = totalNumber + member;
    END LOOP cursor_loop;

    SELECT (totalNumber/cnt) AS '회원의 평균 인원 수';
    -- 6. 커서 닫기
    CLOSE memberCursor;
END $$
DELIMITER ;

-- 스토어드 프로시저 결과 호출
CALL cursor_proc();
