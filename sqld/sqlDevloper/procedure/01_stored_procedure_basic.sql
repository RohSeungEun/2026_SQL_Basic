-- 26/12/06 스토어드 프로시저 복습
-- 환경:  SQL Developer
-- 참고 : 오라클 sql과 다루는 기술
---- 스토어드 프로시저
-- DB에 저장된 객체에서 함수와 프로시저 등이 있음
-- 프로시저 함수는 RETURN문으로 하나의 결과값을 반환함.
-- 프로시저는 OUT 매개변수로 값을 반환하는 방법이 있음.


--- JOB 테이블에 신규 직업 추가 프로시저 예제 작성
-- ** 프로시저 매개변수
-- IN: 입력 매개변수, 아무것도 없을 시 DEFAULT로 IN매개변수임.
-- OUT: 출력 매개변수 (반드시 명시해야 함)
-- IN OUT: 입출력 동시에 한다는 의미임.
CREATE OR REPLACE PROCEDURE myNewJob_proc (
  p_job_id IN JOBS.JOB_ID%TYPE,
  p_job_title IN JOBS.JOB_TITLE%TYPE,
  p_min_sal IN JOBS.JOB_MIN_SALARY%TYPE,
  p_max_sal IN JOBS.JOB_MAX_SALARY%TYPE)
IS
    cnt NUMBER := 0;
BEGIN
  -- 중복 ID 체크
  SELECT COUNT(*) INTO cnt 
  FROM JOBS
  WHERE job_id = p_job_id;

  -- 중복 ID 없을 시 INSERT 추가
  IF cnt = 0 THEN  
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


-- 매개변수 DEFAULT 설정 
-- 매개변수 값 누락 시 '호출 시 인수의 개수나 유형 잘못되었습니다' 문구 출력된다.
-- 매번 매개 변수를 전달하지 않아도 Defalut 값을 설정하면 된다.
CREATE OR REPLACE PROCEDURE myNewJob_proc2 
  p_job_id IN JOBS.JOB_ID%TYPE,
  p_job_title IN JOBS.JOB_TITLE%TYPE,
  p_min_sal IN JOBS.JOB_MIN_SALARY%TYPE:= 10,  -- default 
  p_max_sal IN JOBS.JOB_MAX_SALARY%TYPE:= 100) -- default
IS
BEGIN
  INSERT INTO JOBS (job_id, job_title, min_salary, 
      max_salary, create_date, update_date)
      VALUES (p_job_id, p_job_title, p_min_sal, 
              p_max_sal, SYSDATE, SYSDATE);

EXECUTE myNewJob_proc2('군인', 'SAMPLE JOB3');

SELECT * FROM member WHERE job_id = '군인';
