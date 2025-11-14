set serveroutput on;
drop table dept;
create table dept as select * from department;
-- 제약조건 설정
-- dept 테이블
alter table dept
modify dno constraint dept_dno_pk primary key;

alter table dept
modify dname constraint dept_dname_nn not null;

alter table dept
modify loc constraint dept_loc_nn not null;

alter table emp
modify eno constraint emp_eno_pk primary key;

alter table emp
modify ename constraint emp_ename_nn not null;

alter table emp
modify job constraint emp_job_c check (job in ('CLERK', 'ANALYST', 'MANAGER', 'SALESMAN','PRESIDENT'));

alter table emp
modify salary constraint emp_salary_c check (salary between 800 and 6000);

alter table emp
modify dno constraint emp_dno_nn not null;

alter table emp
modify dno constraint emp_dno_fk references dept;

alter table emp
modify hiredate default sysdate;

select * from user_constraints where table_name in('DEPT', 'EMP');

-- [ 사용자 예외 확인 학습 ]
-- 문제1) emp 테이블에 데이터를 입력할 떄, 발생하는 모든 에러를 확인하고, 처리하여 PL/SQL문을 작성하시오.

insert into emp(dno, eno, ename, job, salary, hiredate) values (10, 8100, 'DEREK', 'SALESMAN', 3500, '90/03/05');
select * from emp;
commit;

-- 사번이 같은 상황
-- ORA-00001: unique constraint (HM01.EMP_ENO_PK) violated
insert into emp(dno, eno, ename, job, salary, hiredate) values (10, 7369, 'DEREK', 'SALESMAN', 3500, '90/03/05');

-- 이름이 같은 상황
-- ORA-01400: cannot insert NULL into ("HM01"."EMP"."ENAME")
insert into emp(dno, eno, ename, job, salary, hiredate) values (20, 8100, null, 'MANAGER', 3500, '90/03/05'); 

-- 직업이 사원데이터에 없는 직업
-- ORA-02290: check constraint (HM01.EMP_JOB_C) violated
insert into emp(dno, eno, ename, job, salary, hiredate) values (10, 8100, 'DEREK', 'CP', 3500, '90/03/05'); 

-- 연봉이 6000을 넘겼을 때
-- ORA-02290: check constraint (HM01.EMP_SALARY_C) violated
insert into emp(dno, eno, ename, job, salary, hiredate) values (10, 8100, 'DEREK', 'CP', 8500, '90/03/05'); 

-- 부서번호가 없는 부서일 때
-- ORA-02291: integrity constraint (HM01.EMP_DNO_FK) violated - parent key not found
insert into emp(dno, eno, ename, job, salary, hiredate) values (60, 8200, 'DEREK', 'MANAGER', 1500, '90/03/05'); 

-- 부서번호를 입력하지 않았을 때
-- ORA-01400: cannot insert NULL into ("HM01"."EMP"."ENAME")
insert into emp(dno, eno, ename, job, salary, hiredate) values (20, 8200, 'DEREK', 'MANAGER', 1500, null); 

declare
    v_emp emp%rowtype;
    -- 사용자 예외 생성

    emp_nn_exception exception;
    pragma exception_init(emp_nn_exception, -1400);
    emp_check_exception exception;
    pragma exception_init(emp_check_exception, -2290);
    emp_fk_exception exception;
    pragma exception_init(emp_fk_exception, -2291);
    
    
begin
    v_emp.eno := &eno;
    v_emp.ename := '&ename';
    v_emp.job := '&job';
    v_emp.salary := &salary;
    v_emp.dno := &dno;
    v_emp.hiredate := sysdate;
    
    insert into emp values v_emp;
    commit;
    dbms_output.put_line(v_emp.eno||'|'||v_emp.ename||'|'||v_emp.job||'|'||v_emp.salary||'|'||v_emp.dno||'|'||v_emp.hiredate);
    dbms_output.put_line('--- 데이터 입력 완료 ---');

exception
    when DUP_VAL_ON_INDEX then dbms_output.put_line('해당 사번은 이미 존재합니다.');
    -- when emp_nn_exception then dbms_output.put_line('사원명과 부서번호는 입력해야 합니다.');
        begin
            dbms_output.put_line('-- 데이터 입력 완료 ---');
            if v_emp.ename is null then dbms_output.put_line('사원명은 필수 입력사항 입니다.');
            end if;
            if v_emp.dno is null then dbms_output.put_line('부서 번호는 필수 입력사항 입니다.');
            end if;            
        end;    
    when emp_check_exception then dbms_output.put_line('업무와 연봉은 정해진 범위의 값을 입력해야 합니다.');
    when emp_fk_exception then dbms_output.put_line('부서번호에 존재하는 값을 입력해야 합니다.');
    when others then dbms_output.put_line(sqlerrm);
end;
/


-- 문제2) emp 테이블에서 부서번호를 수정할 때, 발생하는 에러를 확인하고,처리하여 PL/SQL문을 작성하시오.

-- insert into emp(dno, eno, ename, job, salary, hiredate) values (10, 8100, 'DEREK', 'SALESMAN', 3500, '90/03/05');
-- ORA-02291: integrity constraint (HM01.EMP_DNO_FK) violated - parent key not found
update emp
set dno = 80
where ename = 'DEREK';
select * from emp;

declare
    v_eno emp.eno%type;
    v_dno emp.dno%type;
    
    emp_fk_exception exception;
    pragma exception_init(emp_fk_exception, -2291);

begin
    dbms_output.put_line('--- 사원명을 입력하여 부서번호를 수정합니다 ---');
    v_eno := &eno;
    v_dno := &dno;
    
    -- 사번에 대한 부서번호 수정
    update emp set dno = v_dno where eno = v_eno;
    
    dbms_output.put_line(v_eno || '의 부서번호를' || v_dno || '로 변경하였습니다.');
    commit;
    
exception
    when emp_fk_exception then dbms_output.put_line(v_dno || '에 해당하는 부서는 존재하지 않습니다.');
    when others then dbms_output.put_line(sqlerrm);
    

end;
/


-- 문제3) dept 테이블에 데이터를 입력할 때, 발생하는 모든 에러를 확인하고, 처리하여 PL/SQL문을 작성하시오.
-- ORA-00001: unique constraint (HM01.DEPT_DNO_PK) violated
insert into dept values(10,'TF','SEOUL');

-- ORA-00001: unique constraint (HM01.DEPT_DNAME_U) violated
insert into dept values(50,'SALES','SEOUL');

-- SQL 오류: ORA-01400: cannot insert NULL into ("HM01"."DEPT"."LOC")
insert into dept values(50,'INFO', null);

declare
    v_dept dept%rowtype;
    -- 사용자 정의 예외
    dept_nn_exception exception;
    pragma exception_init(dept_nn_exception, -1400);
    
begin
    dbms_output.put_line('--- 부서 데이터를 입력합니다.---');
    v_dept.dno := &dno;
    v_dept.dname := '&dname';
    v_dept.loc := '&loc';
    
    -- 부서 데이터 입력
    insert into dept values v_dept;
       
    dbms_output.put_line(v_dept.dno || '부서의 데이터를 추가하였습니다.');
    commit;
    
exception
    when DUP_VAL_ON_INDEX then dbms_output.put_line('부서번호와 부서명은 유일한 값을 입력해야 합니다.');
    when dept_nn_exception then dbms_output.put_line('지역명은 반드시 입력해야 합니다.');
    when others then dbms_output.put_line(sqlerrm);
end;
/




-- 문제4) dept 테이블에서 부서번호를 수정할 때, 발생하는 에러를 확인하고, 처리하여 PL/SQL문을 작성하시오.
-- ORA-02292: integrity constraint (HM01.EMP_DNO_FK) violated - child record found
update dept set dno = 60 where dname = 'SALES'; 

declare
    v_dname dept.dname%type;
    v_dno dept.dno%type;
    
    -- 사용자정의 예외
    dept_fk_exception exception;
    pragma exception_init(dept_fk_exception, -2292);
    
begin
    dbms_output.put_line('부서 번호를 수정합니다.');
    v_dname := '&dname';
    v_dno := &dno;
    
    -- 부서명에 대한 부서번호를 수정
    update dept set dno = v_dno where dname = v_dname;
    
    dbms_output.put_line(v_dname || '부서의 부서번호를' || v_dno || '로 수정하였습니다.');

exception
    when dept_fk_exception then dbms_output.put_line(v_dname || '의 부서번호는 변경할 수 없습니다.');
    when others then dbms_output.put_line(sqlerrm);

end;
/

-- [ 사용자 예외 확인학습 2 ] - 에러 상황이 아니지만 시스템 예외로 처리하는 경우 - NO_DATA_FOUND

-- 문제1) 사원명을 입력하여 사원의 사번, 사원명, 연봉, 성과급, 총연봉을 출력하시오.
-- 성과급은 null일 때, 0으로 처리하시오.
-- 총연봉은 연봉과 성과급을 더하여 처리하시오.
-- 입력한 사원이 없을 경우 사용자 예외를 처리하시오. 

declare
    v_ename emp.ename%type;
    v_eno emp.eno%type;
    v_salary emp.salary%type;
    v_commission emp.commission%type;
    v_sum emp.salary%type;
    
begin

    select ename, eno, salary, nvl(commission,0), salary+nvl(commission, 0)
    into v_ename, v_eno, v_salary, v_commission, v_sum
    from emp
    where ename = '&ename';
    
    if v_commission is null then
        v_commission := 0;
    end if;
    
    dbms_output.put_line(v_eno ||'|'|| v_ename ||'|'|| v_salary ||'|'|| v_commission ||'|'|| v_sum);

exception
    when NO_DATA_FOUND then dbms_output.put_line('해당 사원은 없습니다.');
    when others then dbms_output.put_line(sqlerrm);

end;
/

-- [ 사용자 예외 확인학습 3 ] - 에러 상황이 아니고, 사용자 예외로 처리하는 경우
-- 문제6) 사원명을 입력하여 사원의 연봉을 10%인상하시오.
-- 사원명이 있을 경우에는 사번,사원명,업무,인상된 연봉을 출력하시오.
-- 사원명이 없을 경우에는 사용자 예외를 정의하여 처리하시오.(2가지 방법)

-- 1번 방법
declare
    v_emp emp%rowtype;
    not_found_exception exception;
begin
    v_emp.ename := '&ename';
    
    update emp set salary = salary + salary * 0.1 where ename = v_emp.ename;
    
    if sql%notfound then
        raise not_found_exception;
    else
        commit;
        select * into v_emp 
        from emp
        where ename = v_emp.ename;
        dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary);
    end if;
    
exception
    when not_found_exception then dbms_output.put_line(v_emp.ename || '(이)란사원은 없습니다.');
    when others then dbms_output.put_line(sqlerrm);
    
end;
/

-- 2번 방법
declare
    v_emp emp%rowtype;
begin
    v_emp.ename := '&ename';
    
    update emp set salary = salary + salary*0.1 where ename = v_emp.ename;
    
    if sql%notfound then
        raise_application_error(-20000, v_emp.ename || '란 사원은 없습니다.');
    else
        commit;
        select * into v_emp 
        from emp
        where ename = v_emp.ename;
        dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary);
    end if;
    
exception
    when others then dbms_output.put_line(sqlerrm);
    
end;
/

--##########################################################################
-- [ Pl/SQL 종합 문제 ]
-- 문제1) 업무를 입력하여, 업무에 해당하는 사원의 사번, 사원명, 업무, 연봉, 성과급, 총연봉, 부서번호, 부서명, 지역명을 출력하시오.
-- 성과급이 없는 경우는 0으로 처리하시오.
-- 총연봉에 대한 내림차순으로 출력하고, 총연봉이 같으면 사번순으로 출력하시오.
-- EMP_RECORD를 사용하여 문제를 해결하시오.
-- eno와 dno는 not null로 설정하시오.
-- job과 hiredate는 default로 지정하여, 'SALESMAN',sysdate로 기본값을 설정하시오.
-- 업무에 해당하는 사원수를 출력하시오.
-- 해당 업무가 없는 경우에는 예외 처리를 하시오.
-- 3가지 반복문으로 커서를 사용하여 문제를 해결하시오.

-- 1번 방법: 기본 loof문

declare
    -- 레코드 생성
    type EMP_RECORD is record (
    eno emp.eno%type not null := 0,
    ename emp.ename%type,
    job emp.job%type default 'SALES',
    salary emp.salary%type,
    hiredate emp.hiredate%type default sysdate,
    commission emp.commission%type,
    sum number (7,2),
    dno dept.dno%type not null := 0,
    dname dept.dname%type,
    loc dept.loc%type
    );
    
    -- 레코드변수
    r_emp EMP_RECORD;
    
    -- 입력변수
    v_job emp.job%type := '&job';
    -- 개수 변수 (for loop에서만 사용)
    v_cnt number := 0;
    
    -- 커서
    cursor c1 is 
    select eno, ename, job, hiredate, salary, nvl(commission,0) commission, salary+nvl(commission, 0) sum, e.dno dno, dname, loc
    from emp e inner join dept d
    on e.dno = d.dno
    where job = v_job
    order by 10 desc, eno;
    
    -- 사용자 예외
    not_found_job_exception exception;
begin
    
    -- 1번 방법: 기본 loop문
    dbms_output.put_line('ENO | ENAME | JOB | SALARY | HIREDATE | COMMISSION | SUM | DNO | DNAME | LOC');
    dbms_output.put_line('~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~');
    
    open c1;
    loop
        fetch c1 into r_emp;
        
        -- 예외 처리
        if c1%found then
            raise not_found_job_exception;
        end if;
        
        exit when c1%notfound;
        
        dbms_output.put_line(r_emp.eno||'|'|| r_emp.ename||'|'|| r_emp.job||'|'||r_emp.salary||'|'||
        r_emp.hiredate||'|'||r_emp.commission||'|'||r_emp.sum||'|'||r_emp.dno||'|'||r_emp.dname||'|'||r_emp.loc);
    end loop;
    dbms_output.put_line('사원수:'||c1%rowcount);
    close c1;
      
    
    -- 2번 방법: while loop문
    /*
    open c1;
    
    while c1%isopen loop
        fetch c1 into r_emp;
        
        -- 예외 처리 -> 수정이 필요함.
        
        --if c1%notfound then
        --    raise not_found_job_exception;
        --end if;
                
        -- 데이터의 존재 유무
        if c1%found then
            dbms_output.put_line(r_emp.eno||'|'|| r_emp.ename||'|'|| r_emp.job||'|'||r_emp.salary||'|'||
            r_emp.hiredate||'|'||r_emp.commission||'|'||r_emp.sum||'|'||r_emp.dno||'|'||r_emp.dname||'|'||r_emp.loc);
        else 
            dbms_output.put_line('사원수:'||c1%rowcount);
            close c1;
        end if;

    end loop;
    */
    
    -- 3번 방법: for loop문
    /*
    open c1;
    fetch c1 into r_emp;
    
    if c1%notfound then
            raise not_found_job_exception;
    end if;
     
    close c1;
    -- 예외 처리 -> for loop에서는 커서의 속성이 사용 불가
    for r_emp in c1 loop
        v_cnt := v_cnt + 1;
        dbms_output.put_line(r_emp.eno||'|'|| r_emp.ename||'|'|| r_emp.job||'|'||r_emp.salary||'|'||
        r_emp.hiredate||'|'||r_emp.commission||'|'||r_emp.sum||'|'||r_emp.dno||'|'||r_emp.dname||'|'||r_emp.loc);
    end loop;
    dbms_output.put_line('사원수:' || v_cnt);
    */
    
exception    
    when not_found_job_exception then dbms_output.put_line(v_job || '입력한 업무에 근무하는 사원은 존재하지 않습니다.'); 
    

end;
/

--#############################################################################
-- 문제2) dept 테이블의 모든 정보를 담는 레코드 DEPT_RECORD를 생성하시오.
-- DEPT_RECORD의 멤버변수 중에서 dno는 not null로 설정하고, dname과 loc는 default로 지정하고, 각각 'SALES', 'SEOUL'로 설정하시오.
-- ★ emp 테이블의 모든 컬럼 정보와 DEPT_RECORD의 레코드 변수를 멤버변수로 갖는 레코드 EMP_RECORD를 생성하시오.
-- EMP_RECORD의 멤버변수 중에서 eno는 not null로 설정하고, job과 hiredate는 default로 지정하여, 각각 'SALESMAN', sysdate로 설정하시오.
-- EMP_RECORD의 멤버변수 중에서 dno는 not null로 설정하시오.
-- EMP_RECORD의 레코드 변수 r_emp를 선언하여, emp 테이블과 dept 테이블에 각4건의 데이터를 추가하시오.
-- emp와dept 테이블에 데이터를 추가할 때, 발생하는 제약조건에 대한 예외를 생성하여 예외가 발생할 때 처리하시오.
-- 제약조건:
-- emp 테이블: eno(pk, unique), ename(not null), job(check), salary(check), dno(not null, fk)
-- dept 테이블: dno(pk, unique), dname(not null), loc(not null)
-- 데이터가 정상적으로 추가되고 난 후에는 전체 사원의 정보를 출력하시오.

declare
    -- dept record 생성
    type DEPT_RECORD is record (
    dno dept.dno%type not null := 0,
    dname dept.dname%type default 'SALES',
    loc dept.loc%type default 'SEOUL'
    );
    
    -- emp record 생성
    type EMP_RECORD is record (
    eno emp.eno%type not null := 0,
    ename emp.ename%type,
    job emp.job%type default 'SALESMAN',
    manager emp.manager%type,
    salary emp.salary%type,
    commission emp.commission%type,
    hiredate emp.hiredate%type default sysdate,
    dno emp.dno%type not null := 0,
    -- dept_record의 변수
    dept DEPT_RECORD
    );
    -- 레코드 변수
    r_emp EMP_RECORD;
    
    -- 커서
    cursor c1 is select * from dept;
    cursor c2 is select * from emp;

    -- 사용자 예외
    unique_exception exception;
    pragma exception_init(unique_exception, -1);
    not_null_exception exception;
    pragma exception_init(not_null_exception, -1400);
    check_exception exception;
    pragma exception_init(check_exception, -2290);
    fk_emp_exception exception;
    pragma exception_init(fk_emp_exception, -2291);
    fk_dept_exception exception;
    pragma exception_init(fk_dept_exception, -2292);
    
begin
    
    -- 1.부서 정보 입력
    r_emp.dept.dno := &dno;
    r_emp.dept.dname := '&dname';
    r_emp.dept.loc := '&loc';
    -- insert into dept values(r_emp.dept.dno, r_emp.dept.dname, r_emp.dept.loc);
    insert into dept values r_emp.dept;
    commit;
    
    -- basic loop문
    /*
    open c1;
    loop
        fetch c1 into r_emp.dept;
        exit when c1%notfound;
        dbms_output.put_line(r_emp.dept.dno ||'|'|| r_emp.dept.dname ||'|'|| r_emp.dept.loc);
    end loop;
    dbms_output.put_line('부서:' || c1%rowcount);
    close c1;
    */
    -- while loop문
    /*
    open c1;
    while c1%isopen loop
        fetch c1 into r_emp.dept;
        exit when c1%found;
        dbms_output.put_line(r_emp.dept.dno ||'|'|| r_emp.dept.dname ||'|'|| r_emp.dept.loc);
    end loop;
        dbms_output.put_line('부서:' || c1%rowcount);
    close c1;
    */
    
    -- 3번 방법: for loop -> 중첩 레코드를 인식하지 못함
    for r_emp in c1 loop
        dbms_output.put_line(r_emp.dno ||'|'|| r_emp.dname ||'|'|| r_emp.loc);
    end loop;
    /*
    -- 2. 사원 정보 입력
    r_emp.eno := &eno;
    r_emp.ename := '&ename';
    r_emp.job := '&job';
    r_emp.salary := &salary;
    r_emp.dno := &dno;
    insert into emp(eno,ename,job,salary,dno) values (r_emp.eno, r_emp.ename, r_emp.job, r_emp.salary, r_emp.dno);
    commit;
    */
    -- 사원 데이터 출력
    -- 1번: basic loop문
    /*
    open c2;
    loop
        fetch c2 into r_emp.eno, r_emp.ename, r_emp.job, r_emp.manager, r_emp.hiredate, r_emp.salary, r_emp.commission, r_emp.dno;
        exit when c2%notfound;
        dbms_output.put_line(r_emp.eno ||'|'|| r_emp.ename ||'|'|| r_emp.job ||'|'|| r_emp.manager ||'|'|| 
        r_emp.hiredate ||'|'|| r_emp.salary ||'|'|| r_emp.commission ||'|'|| r_emp.dno);
    end loop;
    close c2;
    */
    -- 2번: while loop문
    /*
    open c2;
    while c2%isopen loop
        fetch c2 into r_emp.eno, r_emp.ename, r_emp.job, r_emp.manager, r_emp.hiredate, r_emp.salary, r_emp.commission, r_emp.dno;
        if c2%found then
            dbms_output.put_line(r_emp.eno ||'|'|| r_emp.ename ||'|'|| r_emp.job ||'|'|| r_emp.manager ||'|'|| 
            r_emp.hiredate ||'|'|| r_emp.salary ||'|'|| r_emp.commission ||'|'|| r_emp.dno);
        else
            close c2;
        end if;
        
    end loop;
    close c2;
    */
    /*
    -- 3번: for loop문
    for r_emp in c2 loop
        dbms_output.put_line(r_emp.eno ||'|'|| r_emp.ename ||'|'|| r_emp.job ||'|'|| r_emp.manager ||'|'|| 
        r_emp.hiredate ||'|'|| r_emp.salary ||'|'|| r_emp.commission ||'|'|| r_emp.dno);
    end loop;
    */
exception
    when unique_exception then dbms_output.put_line('부서번호와 사번은 유일한 값이어야 합니다.');
    when not_null_exception then dbms_output.put_line('부서명과 지역명을 반드시 입력해야 합니다.');
    when check_exception then dbms_output.put_line('업무와 연봉은 범위 안의 값을 입력해야 합니다.');
    when fk_emp_exception then dbms_output.put_line('부서번호는 부서 테이블에 존재하는 부서번호를 입력해야 합니다.');
    when fk_dept_exception then dbms_output.put_line('사원 테이블에 사원이 존재할 경우에는 부서번호의 변경이 불가합니다.');
    when others then dbms_output.put_line(sqlerrm); 
end;
/
commit;
select * from dept;

drop table emp;







































