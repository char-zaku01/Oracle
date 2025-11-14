-- 문제4) dept 테이블의 모든 정보를 출력하시오.
-- 1번 기본 loop문
declare
    v_dept dept%rowtype;
    -- 커서 선언
    cursor c1 is select * from dept;

begin
    open c1;
    
    loop
        fetch c1 into v_dept;
        -- fetch c1 into v_dept.dno, v_dept.dname, v_dept.loc;
        exit when c1%notfound;
        dbms_output.put_line(v_dept.dno || v_dept.dname || v_dept.loc);
    end loop;
    dbms_output.put_line('부서의 개수:' || c1%rowcount);
    close c1;
end;
/

-- 2번 while문
declare
    v_dept dept%rowtype;
    -- 커서 선언
    cursor c1 is select * from dept;

begin
    open c1;
        
    while c1%isopen loop
        fetch c1 into v_dept.dno, v_dept.dname, v_dept.loc;
        if c1%found then
            dbms_output.put_line(v_dept.dno || v_dept.dname || v_dept.loc);
        elsif c1%notfound then
            dbms_output.put_line('부서의 개수:' || c1%rowcount);
            close c1;
        end if; 
    end loop;
    
end;
/

-- 3번 for loop문
declare
    v_dept dept%rowtype;
    v_cnt number := 0;
    -- 커서 선언
    cursor c1 is select * from dept;

begin
        
    for v_dept in c1 loop
            dbms_output.put_line(v_dept.dno || v_dept.dname || v_dept.loc);
            v_cnt := v_cnt +1;
    end loop;
    
    dbms_output.put_line('부서의 개수:' || v_cnt);
end;
/

-- 문제5) 부서번호를 해당 부서에서 근무하는 모든 사원의 사번,사원명,부서번호,업무,연봉,성과급을 출력하시오.
-- 성과급이 널일 때는 0으로 출력하시오.
-- 각 부서에서 근무하는 사원수를 출력하시오.
-- 3가지의 반복문과 커서를 사용하시오.

-- 1번 기본loop문
declare
    v_emp emp%rowtype;
    cursor c1 is select * from emp where dno = &dno;
    v_commission number(7,2);

begin
    open c1;
     
    loop
        fetch c1 into v_emp;
        if v_emp.commission is null then
            v_emp.commission := 0;
        end if;
        exit when c1%notfound;
        dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary ||'|'|| v_emp.commission||'|'||v_emp.dno); 
    end loop;
    dbms_output.put_line('부서별 사원:' || c1%rowcount);
    close c1;
    
end;
/

-- 2번 while문
declare
    v_emp emp%rowtype;
    cursor c1 is select * from emp where dno = &dno;
    v_commission number(7,2);

begin
    open c1;
    
    while c1%isopen loop
        
        fetch c1 into v_emp;
        if v_emp.commission is null then
           v_emp.commission := 0;
        end if;
        if c1%found then
            dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary ||'|'|| v_emp.commission||'|'||v_emp.dno); 
        elsif c1%notfound then
            dbms_output.put_line('부서별 사원:' || c1%rowcount);
            close c1;
        end if;
    end loop;
    
end;
/

-- 3번 for loop문
declare
    v_emp emp%rowtype;
    v_dno number(2);
    v_cnt number := 0;
    -- 커서 선언
    cursor c1 is select * from emp where dno = &dno;

begin
    for v_emp in c1 loop
            dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary ||'|'|| v_emp.commission||'|'||v_emp.dno); 
        v_cnt := v_cnt + 1;
        v_dno := v_emp.dno;
    end loop;
    dbms_output.put_line(v_dno || '부서의 개수:' || v_cnt);
end;
/

-- 문제6) 부서번호를 입력하여, 해당 부서의 부서번호, 사원수, 총연봉,평균연봉,최고연봉,최저연봉을 출력하시오.
-- 평균연봉은 소숫점 둘째 자리까지 반올림하여 표시하시오.
-- 3가지 반복문과 커서를 사용하시오.

-- 1번 기본 loop문
declare
    v_dno number(2);
    v_cnt number;
    v_sum number;
    v_avg number(7,2);
    v_max number;
    v_min number;
    
    cursor c1 is 
    select dno, count(*), sum(salary),avg(salary), max(salary), min(salary) 
    from emp 
    group by dno
    having dno = 10;
begin
    open c1;
    dbms_output.put_line('DNO'||','||'CNT'||','||'SUM'||','||'AVG'||','||'MAX'||','||'MIN');
    loop
        fetch c1 into v_dno, v_cnt, v_sum,v_avg, v_max, v_min;
        exit when c1%notfound;
        dbms_output.put_line(v_dno||'|'||v_cnt||'|'||v_sum||'|'||v_avg||'|'||v_max||'|'||v_min);
    end loop;
    close c1;
end;
/

-- 2번 while문
declare
    v_dno number(2);
    v_cnt number;
    v_sum number;
    v_avg number(7,2);
    v_max number;
    v_min number;
    
    cursor c1 is 
    select dno, count(*), sum(salary),avg(salary), max(salary), min(salary) 
    from emp 
    group by dno
    having dno = 10;
begin
    open c1;
    dbms_output.put_line('DNO'||','||'CNT'||','||'SUM'||','||'AVG'||','||'MAX'||','||'MIN');
    while c1%isopen loop
        fetch c1 into v_dno, v_cnt, v_sum,v_avg, v_max, v_min;
        if c1%found then
            dbms_output.put_line(v_dno||'|'||v_cnt||'|'||v_sum||'|'||v_avg||'|'||v_max||'|'||v_min);
        else
            close c1;
        end if;
    end loop;
end;
/

-- 3번 for loop문
/*
declare
    v_dno number(2);
    v_cnt number := 0;
    v_sum number;
    v_avg number(7,2);
    v_max number;
    v_min number;
    
    cursor c1 is 
    select dno,count(*),sum(salary),avg(salary),max(salary),min(salary) 
    from emp 
    group by dno
    having dno = 10;
begin
    
    dbms_output.put_line('DNO'||','||'CNT'||','||'SUM'||','||'AVG'||','||'MAX'||','||'MIN');
    for v_emp in c1 loop
        dbms_output.put_line(v_emp.dno||'|'||v_emp.cnt||'|'||v_emp.sum||'|'||v_emp.avg||'|'||v_emp.max||'|'||v_emp.min);
    end loop;

end;
/
*/

-- ############################################################################
-- [ Record 레코드의 활용 ]
-- 문제1) 부서번호, 부서명, 지역명을 갖는 레코드를 생성하고, 값을 할당하여 출력하시오.

-- 1. 레코드의 데이터 추가
declare
    -- 레코드 정의
    type RECORD_DEPT is record (
        dno number(2) not null := 10,
        dname varchar2(14),
        loc varchar2(13)
    );
    -- 레코드 변수 선언
    r_dept RECORD_DEPT;
begin
    r_dept.dno := '50';
    r_dept.dname := 'INFO';
    r_dept.loc := 'PUSAN';
    
    dbms_output.put_line(r_dept.dno || r_dept.dname || r_dept.loc);
    
    -- 1.dept 테이블에 데이터를 추가하는 방법 1번
    -- insert into dept values (r_dept.dno, r_dept.dname, r_dept.loc);
    -- commit;
    
    -- 2.dept 테이블에 데이터를 추가하는 방법 2번
    insert into dept values r_dept;
    commit;
    
end;
/

-- 2. 레코드에 데이터 수정
declare
    -- 레코드 정의
    type RECORD_DEPT is record (
        dno number(2) not null := 10,
        dname varchar2(14),
        loc varchar2(13)
    );
    -- 레코드 변수 선언
    r_dept RECORD_DEPT;
begin
    r_dept.dno := '50';
    r_dept.dname := 'SALES';
    r_dept.loc := 'LA';
    
    -- 데이터 수정
    update dept
    set dname = r_dept.dname, loc = r_dept.loc
    where dno = r_dept.dno;
    commit;
    dbms_output.put_line(r_dept.dno || r_dept.dname || r_dept.loc);
    
    -- 1.dept 테이블에 데이터를 추가하는 방법 1번
    
    
end;
/

-- 3. 레코드에 데이터 삭제
declare
    -- 레코드 정의
    type RECORD_DEPT is record (
        dno number(2) not null := 10,
        dname varchar2(14),
        loc varchar2(13)
    );
    -- 레코드 변수 선언
    r_dept RECORD_DEPT;
begin
    r_dept.dno := '50';
    
    -- 데이터 삭제
    delete from dept
    where dno = r_dept.dno;
    commit;
    dbms_output.put_line(r_dept.dno || r_dept.dname || r_dept.loc);

    
end;
/

-- 문제2) emp의 모든 컬럼을 갖는 레코드 EMP_RECORD를 생성하시오.
-- 레코드의 멤버변수 중에서 eno, dno는 not null로 지정하고, 각각 초기값을 1000, 10으로 설정하시오.
-- 레코드의 멤버변수 중에서 hiredate는 default값을 sysdate로 설정하시오.
-- 레코드 변수 r_emp를 선언하고, 레코드 변수의 각 값을 입력화면으로 입력하시오.
-- hiredate는 입력을 생략하시오.
-- commission은 dno가 30일 때만 입력하도록 하시오.
-- 레코드 변수의 값을 emp 테이블에 입력하고,확인하시오.

-- emp의 dno에 primary key 제약조건 추가
alter table emp 
modify eno constraint emp_eno_pk primary key;

select * from user_constraints where table_name = 'EMP';

-- 문제점 발생: 동일한 사번을 입력했을 때 에러 발생

declare
    -- 레코드 정의
    type RECORD_EMP is record(
        dno emp.dno%type not null := 10,
        eno emp.eno%type not null := 1000,
        ename emp.ename%type,
        job emp.job%type,
        manager emp.manager%type,
        hiredate emp.hiredate%type date := sysdate,
        salary emp.salary%type,
        commission emp.commission%type
    );
    -- 레코드 변수 선언
    r_emp RECORD_EMP;
begin
    r_emp.dno := &dno;
    r_emp.eno := &eno;
    r_emp.ename := '&ename';
    r_emp.job := '&job';
    r_emp.manager := &manager;
    r_emp.salary := &salary;
    
    if r_emp.dno = 30 then 
        r_emp.commission := &commission;
    end if;
    
    insert into emp values r_emp;
    commit;

    dbms_output.put_line(r_emp.eno);
    -- dbms_output.put_line(r_emp.dno||'|'|| r_emp.eno||'|' ||r_emp.ename||'|'||r_emp.job||'|'||r_emp.manager||'|'||r_emp.hiredate||'|'||r_emp.salary||'|'||r_emp.commission);
exception
    -- when DUP_VAL_ON_INDEX then dbms_output.put_line(sqlerrm);
    when DUP_VAL_ON_INDEX then dbms_output.put_line(r_emp.eno||'는 중복되는 사번입니다.');
    when others then dbms_output.put_line('입력 에러가 발생하였습니다.');
end;
/

-- 오라클 시스템 예외
-- 문제3) 연봉을 입력하여 사번, 사원명, 연봉을 출력하는 PL/SQL을 작성하시오.
-- emp 테이블을 사용하시오.
-- SALARY_RECORD 레코드를 생성하여 사용하시오.
-- 입력한 연봉에 해당하는 사원이 없을 때와 2건 이상일 때의 예외를 확인하고, 예외를 처리하시오.
-- ORA-01422: exact fetch returns more than requested number of rows
declare
    -- 레코드 정의
    type SALARY_RECORD is record(
    eno emp.eno%type,
    ename emp.ename%type,
    salary emp.salary%type
       
    );
    r_emp SALARY_RECORD;
    v_salary number(7,2);
begin
    v_salary := &salary;
        
    select eno, ename, salary
    into r_emp.eno, r_emp.ename, r_emp.salary
    from emp
    where salary = v_salary;
    
    dbms_output.put_line(r_emp.eno||'|'||r_emp.ename||'|'||r_emp.salary);
    
exception 
    when NO_DATA_FOUND then dbms_output.put_line('입력한 연봉에 대한 데이터가 없습니다.'); 
    when TOO_MANY_ROWS then dbms_output.put_line('입력한 연봉에 해당하는 사원이 2명 이상입니다.'); 
    when others then dbms_output.put_line(sqlerrm);
end;
/
drop table emp;
drop table dept;

create table emp as select * from employee;
create table dept as select * from department;

desc emp;
desc dept;

-- dept 테이블에 dno에 PK를 설정
-- emp 테이블의 eno에 PK를 설정, dno에 FK를 설정
alter table emp 
modify eno constraint emp_eno_pk primary key;

alter table emp
modify dno constraint emp_dno_fk references dept;

alter table dept
modify dno constraint dept_dno_pk primary key;

select * from user_constraints where table_name in ('DEPT', 'EMP');

-- 문제4) 부서번호를 입력하여 해당 부서를 삭제하는 PL/SQL문을 작성하시오.
-- 삭제하려는 부서에 해당하는 사원이 존재할 때 발생하는 예외를 확인하고, 예외를 처리하시오.
-- FK 제약조건 검증
-- ORA-02292: integrity constraint (HM01.EMP_DNO_FK) violated - child record found
delete from dept where dno = 30;

-- 30번 부서를 삭제하려고 할 때 발생하는 에러
-- ORA-02292: integrity constraint (HM01.EMP_DNO_FK) violated - child record found
declare
    v_dno dept.dno%type;
    -- 사용자 정의 예외 (참조 무결성에 위배)
    val_exists_exception exception;
    pragma exception_init(val_exists_exception,-2292);
begin
    dbms_output.put_line('-----삭제할 부서번호를 입력하시오------');
    v_dno := &dno;
    
    -- 부서 삭제
    delete from dept where dno = v_dno;
    commit;
    
    dbms_output.put_line(v_dno || '번 부서가 삭제되었습니다.');
exception
    when val_exists_exception then dbms_output.put_line(v_dno ||'번 부서는 사원이 존재하므로 삭제할 수 없습니다.'); 

end;
/

-- emp 테이블의 ename 컬럼에 unique 제약조건 설정
alter table emp
modify ename constraint emp_ename_u unique;
-- emp 테이블의 job 컬럼에 not null 제약조건 설정
alter table emp
modify job constraint emp_job_nn not null;
-- emp 테이블의 salary 컬럼에 check 제약조건 설정
alter table emp
modify salary constraint emp_salary_c check(salary between 500 and 5000);

select * from user_constraints where table_name in ('DEPT', 'EMP');

-- 문제5) 사원의 사번, 사원명, 업무, 연봉, 부서번호를 입력할 때, 사원에 대해서 not null, unique , check, foreign key에 대한 예외를 확인하고,
-- 사용자 예외를 정의하여 처리하도록 하시오
-- emp_ename_unique_exception
-- emp_job_nn_exception
-- emp_salary_check_exception
-- emp_dno_fk_exception

    
-- ename unique 값을 입력
-- ORA-00001: unique constraint (HM01.EMP_ENAME_U) violated
insert into emp (eno,ename,job,salary,dno) values (9000,'SCOTT','MANAGER',3500,10);

-- job에 null 값을 입력
-- SQL 오류: ORA-01400: cannot insert NULL into ("HM01"."EMP"."JOB")
insert into emp (eno,ename,job,salary,dno) values (9000,'KIM',null,3500,10);
    
-- salary 6000을 입력
-- ORA-02290: check constraint (HM01.EMP_SALARY_C) violated
insert into emp (eno,ename,job,salary,dno) values (9000,'KIM','MANAGER',6000,10);

-- ORA-02291: integrity constraint (HM01.EMP_DNO_FK) violated - parent key not found
insert into emp (eno,ename,job,salary,dno) values (9000,'KIM','MANAGER',3500,50);

declare
    v_emp emp%rowtype;
    -- 사용자 예외 선언
    emp_ename_unique_exception exception;
    pragma exception_init(emp_ename_unique_exception, -1);
    emp_job_nn_exception exception;
    pragma exception_init(emp_job_nn_exception, -1400);
    emp_salary_check_exception exception;
    pragma exception_init(emp_salary_check_exception, -2290);
    emp_dno_fk_exception exception;
    pragma exception_init(emp_dno_fk_exception, -2291);

begin
    dbms_output.put_line('--- 사원의 데이터를 입력하시오. ---');
    v_emp.eno := &eno;
    v_emp.ename := '&ename';
    v_emp.job := '&job';
    v_emp.salary := &salary;
    v_emp.dno := &dno;
    
    -- 데이터 입력
    insert into emp values v_emp;
    commit;
    dbms_output.put_line(v_emp.eno || v_emp.ename || v_emp.job || v_emp.salary || v_emp.dno);
    dbms_output.put_line(v_emp.eno || '--- 의 데이터를 추가하였습니다. ---');
    
exception
    when emp_ename_unique_exception then dbms_output.put_line('사원명은 유일해야 합니다.');
    when emp_job_nn_exception then dbms_output.put_line('null은 입력할 수 없습니다.');
    when emp_salary_check_exception then dbms_output.put_line('입력할 수 있는 연봉의 범위를 벗어났습니다.');
    when emp_dno_fk_exception then dbms_output.put_line(v_emp.dno || '부서는 존재하지 않습니다.');
    when others then dbms_output.put_line(sqlerrm);
end;
/

-- 문제6) 사번을 입력하여 해당 사원의 정보를 삭제하는 PL/SQL문을 작성하시오.
-- 삭제하려는 사번이 없을 때는 '0개 행 이(가) 삭제되었습니다.'메세지가 출력
-- 위의 상황은 에러가 아닌 정상적인 상황이지만, 사용자에게는 예외로 처리를 해야 함.
delete from emp where eno = 9000;
commit;

-- 1번 방법
declare
    v_eno emp.eno%type;
    not_found_eno_exception exception;
    -- pragma exception_init(); 함수는 사용할 수 없음.
begin
    dbms_output.put_line('--- 삭제할 사원번호를 입력하시오. ---');
    v_eno := &eno;
    
    -- 사원번호로 사원 데이터를 삭제
    delete from emp where eno = v_eno;
    
    -- 예외 발생
    -- sql%notfound: sql문의 실행결과가 없을 때 참이됨
    -- raise: 예외를 강제로 발생시킴
    if sql%notfound then
        raise not_found_eno_exception;
    end if;
    
    commit;
    dbms_output.put_line(v_eno || '사원의 정보를 삭제하였습니다.');
    
exception
    when not_found_eno_exception then dbms_output.put_line(v_eno || '에 해당하는 사원은 존재하지 않습니다.');
    when others then dbms_output.put_line(sqlerrm);
end;
/

-- 2번 방법
-- 사용자지정 예외번호를 부여하는 방법: 20000 ~ 29999까지의 번호를 사용함.
-- 에러가 아닌 상황은 사용자지정 예외번호를 지정하여 사용할 수 있음.
-- raise_application_error(사용자지정 예외번호, 예외메시지) 함수를 사용함.
-- 장점: 예외를 선언하지 않고, exception절도 사용하지 않음.간단하게 사용이 가능
-- 단점: 정상적인 종료 상황이 아닌 것처럼 보임.
declare
    v_eno emp.eno%type;

begin
    dbms_output.put_line('--- 삭제할 사원번호를 입력하시오. ---');
    v_eno := &eno;
    
    -- 사원번호로 사원 데이터를 삭제
    delete from emp where eno = v_eno;
    
    -- 예외 발생
    -- sql%notfound: sql문의 실행결과가 없을 때 참이됨
    -- raise_application_error() 함수를 사용
    if sql%notfound then
        raise_application_error(-20001, v_eno || '번에 해당하는 사원은 존재하지 않습니다.'); 
    end if;
    
    commit;
    dbms_output.put_line(v_eno || '사원의 정보를 삭제하였습니다.');
end;
/


















