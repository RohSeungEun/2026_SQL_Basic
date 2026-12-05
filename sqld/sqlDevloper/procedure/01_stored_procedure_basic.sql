-- 26/12/06 스토어드 프로시저 복습
-- 환경:  SQL Developer
-- 참고 : 오라클 sql과 다루는 기술

---- 스토어드 프로시저
-- DB에 저장된 객체에서 함수와 프로시저 등이 있음
-- 프로시저 함수는 RETURN문으로 하나의 결과값을 반환함.
-- 프로시저는 OUT 매개변수로 값을 반환하는 방법이 있음.
-- 프로시저: DML문 이용해 다양한 값 처리 할 수 있지만 반환값이 없다.
-- 프로시저에서 RETURN문시 값 반환이 아니라 나머지 로직 처리하지 않고 수행 종료.

-- 책에서 작성하는 명명법 
-- 1. 변수 : v +(n: 숫자, d: 날짜, s: 문자) + 변수 설명 이름
-- 2. 상수 : c + 나머지 변수와 동일함.
-- 3. 매개변수 : p + 나머지 변수와 동일함.
-- 4. 함수 : get(값 가져옴) + 함수 설명+ fn
-- 5. 프로시저 : 처리유형 + 프로시저 설명 + proc
--   ex) 사원급여갱신proc: upd_emp_sal_proc 

-- ** 프로시저 매개변수
-- IN: 입력 매개변수, 아무것도 없을 시 DEFAULT로 IN매개변수임.
-- OUT: 출력 매개변수 (반드시 명시해야 함)
-- IN OUT: 입출력 동시에 한다는 의미임.

-- 매개변수 주의 사항
-- 1) IN 매개변수는 참조만 가능하고, 값을 할당할 수 없음.
-- 2) OUT 매개변수는 값을 전달할 수 있지만 의미 없음.
-- 3) OUT과 IN OUT은 DEFAULT 값 설정할 수 없음.
-- 4) IN 매개변수에는 변수, 상수, 데이터 유형 별 값 전달 가능함
--    => OUT, IN/OUT 매개 변수 전달 시 반드시 변수로 값을 참조하여 전달해야 함.


---1. JOB 테이블에 신규 직업 추가 프로시저 예제 작성
CREATE OR REPLACE PROCEDURE myNewJob_proc (
  p_job_id IN JOBS.JOB_ID%TYPE,
  p_job_title IN JOBS.JOB_TITLE%TYPE,
  p_min_sal IN JOBS.MIN_SALARY%TYPE,
  p_max_sal IN JOBS.MAX_SALARY%TYPE)
IS
    vn_cnt NUMBER := 0;
BEGIN
  -- 중복 ID 체크
  SELECT COUNT(*) INTO vn_cnt 
  FROM JOBS
  WHERE job_id = p_job_id;

  -- 중복 ID 없을 시 INSERT 추가
  IF vn_cnt = 0 THEN  
    INSERT INTO JOBS (job_id, job_title, min_salary, 
      max_salary, create_date, update_date)
      VALUES (p_job_id, p_job_title, p_min_sal, 
              p_max_sal, SYSDATE, SYSDATE);
  ELSE 
    -- 중복 ID 있을 시 UPDATE로 갱신
    UPDATE JOBS
      SET job_title = p_job_title
          min_salary = p_min_sal
          max_salary = p_max_sal,
          update_date = SYSDATE,
      WHERE job_id = p_job_id;
  END IF;
  COMMIT;   -- 트랜잭션 처리
END;

-- 결과치: PROCEDURE (프로시저 이름명)이 컴파일 되었습니다.

-- 프로시저 실행
EXEC myNewJob_proc ('소방관', 'SAMPLE JOB1', 1000, 5990);
-- 결과치: 익명 블록이 완료되었습니다.

-- 매개변수가 1개 이상일 때 매개변수와 입력값을 매핑해서 사용한다.
EXEC myNewJob_proc(p_job_id => '소방관', p_job_title => 'SAMPLE JOB2',
                   P_min_sal => 10000, p_max_sal => 10000000000);

SELECT * FROM jobs WHERE job_id = '소방관';


--- 2.  매개변수 DEFAULT 설정 
-- 매개변수 값 누락 시 '호출 시 인수의 개수나 유형 잘못되었습니다' 문구 출력된다.
-- 매번 매개 변수를 전달하지 않아도 Defalut 값을 설정하면 된다.
CREATE OR REPLACE PROCEDURE myNewJob_proc2 
  p_job_id IN JOBS.JOB_ID%TYPE,
  p_job_title IN JOBS.JOB_TITLE%TYPE,
  p_min_sal IN JOBS.MIN_SALARY%TYPE:= 10,  -- default 
  p_max_sal IN JOBS.MAX_SALARY%TYPE:= 100) -- default
IS
BEGIN
  INSERT INTO JOBS (job_id, job_title, min_salary, 
      max_salary, create_date, update_date)
      VALUES (p_job_id, p_job_title, p_min_sal, 
              p_max_sal, SYSDATE, SYSDATE);



EXECUTE myNewJob_proc2('군인', 'SAMPLE JOB3');

SELECT * FROM member WHERE job_id = '군인';

---3. 프로시저 실행 3 예제 (날짜 갱신)
CREATE OR REPLACE PROCEDURE myNewJob_proc3 (
  p_job_id IN JOBS.JOB_ID%TYPE,
  p_job_title IN JOBS.JOB_TITLE%TYPE,
  p_min_sal IN JOBS.MIN_SALARY%TYPE:=10,
  p_max_sal IN JOBS.MAX_SALARY%TYPE:=100)
  p_update_date OUT JOBS.UPDATE_DATE%TYPE)
IS
    vn_cnt NUMBER := 0;
    vd_current_date JOBS.UPDATE_DATE%TYPE := SYSDATE;
BEGIN
  SELECT COUNT(*) INTO vn_cnt 
  FROM JOBS
  WHERE job_id = p_job_id;

  IF vn_cnt = 0 THEN  
    INSERT INTO JOBS (job_id, job_title, min_salary, 
      max_salary, create_date, update_date)
      VALUES (p_job_id, p_job_title, p_min_sal, 
              p_max_sal, v_current_date, vd_current_date);
  ELSE 
    UPDATE JOBS
      SET job_title = p_job_title
          min_salary = p_min_sal
          max_salary = p_max_sal,
          update_date = vd_current_date,
      WHERE job_id = p_job_id;
  END IF;
  p_update_date := vd_current_date;
  COMMIT;   -- 트랜잭션 처리
END;

-- 프로시저 실행을 위한 익명블록 선언
-- 익명블록에서 프로시저 실행 시 EXEC나 EXECUTE 작성하지 않음(작성 시 오류 발생함.)
DECLARE
  vd_current date JOBS.UPDATE_DATE%TYPE;
BEGIN
  myNewJob_proc3('건축가', 'SAMPLE JOB5', 15000000, vd_current_date);
  DBMS_OUTPUT.PUT_LINE(vd_current_date);
END;

--- IN/OUT 동시 사용 프로시저 예제
CREATE OR REPLACE PROCEDURE parmater_proc(
  p_var1         VARCHAR2,
  p_var2  OUT    VARCHAR2,
  p_var3  IN OUT VARCHAR3)
IS
BEGIN
  DBMS_OUTPUT.PUT_LINE('p_var1 value = ' || p_var1);
  DBMS_OUTPUT.PUT_LINE('p_var2 value = ' || p_var2);
  DBMS_OUTPUT.PUT_LINE('p_var3 value = ' || p_var3);
  
  p_var2 := 'B2';
  p_var3 := 'C2';
END;
-- 결과치: PROCEDURE PARMARTER_PROC이 컴파일 되었습니다.

-- 익명블록에서 프로시저 실행 
DECLARE
  v_var1 VARCHAR2(10) := 'A';
  v_var2 VARCHAR2(10) := 'B';
  v_var3 VARCHAR2(10) := 'C';
BEGIN
  parmater_proc(v_var1,v_var2,v_var3);
  DBMS_OUTPUT.PUT_LINE('p_var2 value = ' || p_var2);
  DBMS_OUTPUT.PUT_LINE('p_var3 value = ' || p_var3);
END;
