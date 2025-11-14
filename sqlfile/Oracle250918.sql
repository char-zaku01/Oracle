

-- [ PL/SQL 확인 학습 ] 
-- 문제1) 연봉이 1000에서 2000(포함) 사이인 사원의 사번, 사원명, 연봉, 성과급 , 총연봉을 출력하시오.
-- 성과급이 널일 때 0으로 처리하시오.
-- 총연봉은 연봉과 성과급을 더해서 출력하시오.
-- 총연봉이 높은 순으로 출력하고, 총연봉이 같을 때는 사번순으로 출력하시오.
-- 사원수를 출력하시오.
-- 데이터의 제목을 출력하시오.
-- 레코드 EMP_RECORD를 생성하여 문제를 처리하시오.
-- basic loop와 for loop를 사용하시오.

-- 1번 basic loop문
/*
declare
    type EMP_RECORD is record(
        eno emp.eno%type := 0,
        ename emp.ename%type,
        salary emp.salary%type,
        commission emp.commission%type,
        sum emp.salary%type
);
    r_emp EMP_RECORD;
    cursor c1 is
    select eno, ename, salary, nvl(commission,0),salary+nvl(commission,0)
    from emp
    where salary between 1000 and 2000
    order by 5 desc, eno;
    v_cnt number := 0;
    
begin
    open c1;
    loop
        fetch c1 into r_emp;
        exit when c1%notfound;
        dbms_output.put_line(r_emp.eno ||'|'|| r_emp.ename ||'|'|| r_emp.salary ||'|'|| r_emp.commission ||'|'|| r_emp.sum);
    end loop;
        dbms_output.put_line('사원수:' || c1%rowcount);
    close c1;

end;
/
*/
-- 2번 for loop문
/*
declare
    type EMP_RECORD is record(
        eno emp.eno%type := 0,
        ename emp.ename%type,
        salary emp.salary%type,
        commission emp.commission%type,
        sum emp.salary%type
);
    r_emp EMP_RECORD;
    cursor c1 is
    select eno, ename, salary, nvl(commission,0) commission,salary+nvl(commission,0) sum
    from emp
    where salary between 1000 and 2000
    order by 5 desc, eno;
    v_cnt number := 0;
    
begin
    for r_emp in c1 loop
    v_cnt := v_cnt + 1;
        dbms_output.put_line(r_emp.eno||'|'||r_emp.ename||'|'||r_emp.salary ||'|'||r_emp.commission||'|'||r_emp.sum);
    end loop;
        dbms_output.put_line('사원수:' || v_cnt);
end;
/
*/
-- 문제2) 모든 사원의 평균연봉보다 많은 연봉을 받고, 이름에 K가 포함된 사원가 같은 부서에서 근무하는 사원의
-- 사번, 사원명, 연봉, 부서번호, 부서명, 지역명을 출력하시오.
-- 연봉이 높은 순으로 출력하시오.
-- 레코드 SAL_RECORD를 생성하여 문제를 처리하시오.
-- 데이터의 제목을 출력하시오.
-- 사원수를 출력하시오.
-- basic loop와 for loop를 사용하시오.

declare
    type SAL_RECORD is record (
        eno emp.eno%type,
        ename emp.ename%type,
        salary emp.salary%type,
        dno dept.dno%type,
        dname dept.dname%type,
        loc dept.loc%type
    );
    r_sal SAL_RECORD;
    v_cnt number := 0;
    cursor c1 is
    select eno, ename, salary, e.dno, dname, loc 
    from emp e inner join dept d
    on e.dno = d.dno
    where salary > (select avg(salary) from emp)
    and e.dno in (select dno from emp where ename like '%K%')
    order by salary desc, e.dno;
    
begin
    open c1;
    loop
        fetch c1 into r_sal;
        exit when c1%notfound;
        dbms_output.put_line(r_sal.eno ||'|'|| r_sal.ename ||'|'|| r_sal.salary ||'|'|| r_sal.dno ||'|'|| r_sal.dname ||'|'|| r_sal.loc);
    end loop;
        dbms_output.put_line('사원수:' || c1%rowcount);
    close c1;
end;
/


declare
    type SAL_RECORD is record (
        eno emp.eno%type,
        ename emp.ename%type,
        salary emp.salary%type,
        dno dept.dno%type,
        dname dept.dname%type,
        loc dept.loc%type
    );
    r_sal SAL_RECORD;
    v_cnt number := 0;
    cursor c1 is
    select eno, ename, salary, e.dno, dname, loc 
    from emp e inner join dept d
    on e.dno = d.dno
    where salary > (select avg(salary) from emp)
    and e.dno in (select dno from emp where ename like '%K%')
    order by salary desc, e.dno;
    
begin
    for r_sal in c1 loop
    v_cnt := v_cnt + 1;
        dbms_output.put_line(r_sal.eno ||'|'|| r_sal.ename ||'|'|| r_sal.salary ||'|'|| r_sal.dno ||'|'|| r_sal.dname ||'|'|| r_sal.loc);
    end loop;
        dbms_output.put_line('사원수:' || v_cnt);
end;
/

-- 문제3) 성과급을 받는 사원의 사번, 사원명, 연봉, 성과급, 총연봉, 부서번호, 부서명을 출력하시오.
-- 총연봉이 높은 순으로 출력하고, 총연봉이 같을 때는 연봉이 높은 순으로 출력하시오.
-- 레코드 COMM_RECORD를 생성하여 문제를 처리하시오.
-- 데이터의 제목을 출력하시오.
-- 사원수를 출력하시오.
-- basic loop와 for loop를 사용하시오.

/*
declare
    type COMM_RECORD is record(
        eno emp.eno%type,
        ename emp.ename%type,
        salary emp.salary%type,
        commission emp.commission%type,
        sum emp.salary%type,
        dno dept.dno%type,
        dname dept.dname%type
    
    );
    r_comm COMM_RECORD;
    cursor c1 is
    select eno, ename, salary, nvl(commission, 0), salary+nvl(commission,0) sum, e.dno, dname 
    from emp e inner join dept d
    on e.dno = d.dno
    where commission is not null
    order by sum desc, salary;
    
begin
    open c1;
    loop
        fetch c1 into r_comm;
        exit when c1%notfound;
        dbms_output.put_line(r_comm.eno ||'|'|| r_comm.ename ||'|'|| r_comm.salary ||'|'|| r_comm.commission ||'|'|| r_comm.sum||'|'||r_comm.dno||'|'||r_comm.dname);
    end loop;
        dbms_output.put_line('사원수:' || c1%rowcount);
    close c1;
end;
/
*/

declare
    type COMM_RECORD is record(
        eno emp.eno%type,
        ename emp.ename%type,
        salary emp.salary%type,
        commission emp.commission%type,
        sum emp.salary%type,
        dno dept.dno%type,
        dname dept.dname%type
    
    );
    r_comm COMM_RECORD;
    v_cnt number := 0;
    cursor c1 is
    select eno, ename, salary, nvl(commission, 0) commission, salary+nvl(commission,0) sum, e.dno, dname 
    from emp e inner join dept d
    on e.dno = d.dno
    where commission is not null
    order by sum desc, salary;
    
begin
    for r_comm in c1 loop
    v_cnt := v_cnt + 1;
        dbms_output.put_line(r_comm.eno ||'|'|| r_comm.ename ||'|'|| r_comm.salary ||'|'|| r_comm.commission ||'|'|| r_comm.sum||'|'||r_comm.dno||'|'||r_comm.dname);
    end loop;
        dbms_output.put_line('사원수:' || v_cnt);
end;
/




-- 문제4) 관리자가 없는 사원과 업무별 최저연봉이 2000미만인 그룹은 제외하고, 업무별 최저연봉을 출력하시오.
-- 최저연봉이 높은 순으로 출력하시오.
-- 데이터의 제목을 출력하시오.
-- basic loop, while loop for loop를 사용하시오.

-- basic loop
declare
    v_job emp.job%type;
    v_min_salary number(7,2);
    cursor c1 is
    select job, min(salary)
    from emp
    where manager is not null
    group by job
    having not min(salary) < 2000
    order by min(salary) desc;


begin
    dbms_output.put_line('JOB | MIN_SALARY');
    dbms_output.put_line('----------------');
    
    open c1;
    loop
        fetch c1 into v_job, v_min_salary;
        exit when c1%notfound;
        dbms_output.put_line(v_job ||'|'|| v_min_salary);
    end loop;
    close c1;

end;
/
-- while loop
declare
    v_job emp.job%type;
    v_min_salary number(7,2);
    cursor c1 is
    select job, min(salary)
    from emp
    where manager is not null
    group by job
    having not min(salary) < 2000
    order by min(salary) desc;


begin
    dbms_output.put_line('JOB | MIN_SALARY');
    dbms_output.put_line('----------------');
    
    open c1;
    while c1%isopen loop
        fetch c1 into v_job, v_min_salary;
        exit when c1%notfound;
        dbms_output.put_line(v_job ||'|'|| v_min_salary);
    end loop;
    close c1;

end;
/

-- for loop
declare
    v_job emp.job%type;
    v_min_salary number(7,2);
    cursor c1 is
    select job, min(salary) min_salary
    from emp
    where manager is not null
    group by job
    having not min(salary) < 2000
    order by min(salary) desc;


begin
    dbms_output.put_line('JOB | MIN_SALARY');
    dbms_output.put_line('----------------');
    
    for i in c1 loop
        dbms_output.put_line(i.job ||'|'|| i.min_salary);
    end loop;

end;
/


-- [ 커서의 다양한 활용 방법 ]
-- 문제1) 부서번호가 10인 사원의 연봉을 10% 인상하시오.
-- 인상된 사원수를 출력하시오.
begin
    update emp set salary = salary + salary * 0.1 where dno = 40;
    
    if sql%found then
        dbms_output.put_line('명의 연봉이 인상되었습니다.');
    elsif sql%notfound then
        dbms_output.put_line('연봉이 인상된 사원이 없습니다.');
    end if;
    
    commit;
    
end;
/

-- 문제2) 업무를 입력하여 해당하는 사원의 데이터를 삭제하시오.
-- 삭제된 사원수를 입력하시오.

begin
    delete from emp where job = '&job';
    
    if sql%found then
        dbms_output.put_line(sql%rowcount || '명의 데이터가 삭제되었습니다.');
    elsif sql%notfound then 
        dbms_output.put_line('삭제된 사원의 정보가 없습니다.');
    end if;
    
    commit;
end;
/

-- 문제3) 10번부서에서 근무하는 사원의 정보를 출력한 후, 20번 부서에서 근무하는 사원의 정보를 출력하시오.]
-- 1번 방법: 커서를 2개 사용
declare
    v_emp emp%rowtype;
    v_cnt number := 0;
    cursor c1 is select * from emp where dno in (10,20);
begin
    dbms_output.put_line('---10번 부서에서 근무하는 사원의 정보---');
    dbms_output.put_line('DNO | ENO | ENAME | JOB | SALARY');
    dbms_output.put_line('~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~');
    
    for v_emp in c1 loop
        if v_emp.dno = 10 then
            v_cnt := v_cnt +1;
            dbms_output.put_line(v_emp.dno ||'|'|| v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary);
        end if;
    end loop;
        dbms_output.put_line('사원수:' || v_cnt);
        
        
    dbms_output.put_line('---20번 부서에서 근무하는 사원의 정보---');
    dbms_output.put_line('DNO | ENO | ENAME | JOB | SALARY');
    dbms_output.put_line('~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~');
    
    for v_emp in c1 loop
        if v_emp.dno = 20 then
            v_cnt := v_cnt +1;
            dbms_output.put_line(v_emp.dno ||'|'|| v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary);
        end if;
    
    end loop;
        dbms_output.put_line('사원수:' || v_cnt);    
    
end;
/

-- 3번방법: 커서 1개를 사용
declare
    v_emp emp%rowtype;
    v_cnt number := 0;
    cursor c1(e_dno emp.dno%type) is select * from emp where dno = e_dno;
begin
    dbms_output.put_line('---10번 부서에서 근무하는 사원의 정보---');
    dbms_output.put_line('DNO | ENO | ENAME | JOB | SALARY');
    open c1(10);
    loop
        fetch c1 into v_emp;
        exit when c1%notfound;
        dbms_output.put_line(v_emp.dno ||'|'|| v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary);
    end loop;
        dbms_output.put_line('사원수:' || c1%rowcount);
    close c1;
        
    dbms_output.put_line('---20번 부서에서 근무하는 사원의 정보---');
    dbms_output.put_line('DNO | ENO | ENAME | JOB | SALARY');
    /*
    open c1(20);
    loop
        fetch c1 into v_emp;
        exit when c1%notfound;
        dbms_output.put_line(v_emp.dno ||'|'|| v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary);
    end loop;
        dbms_output.put_line('사원수:' || c1%rowcount);    
    close c1;
    */
    
    open c1(20);
    while c1%isopen loop
        fetch c1 into v_emp;
        if c1%found then
            dbms_output.put_line(v_emp.dno ||'|'|| v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary);
        elsif c1%notfound then
            dbms_output.put_line('사원수:' || c1%rowcount);    
            close c1;
        end if;       
    end loop;
    
    
    for v_emp in c1(20) loop
            dbms_output.put_line(v_emp.dno ||'|'|| v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary);
       
            dbms_output.put_line('사원수:' || c1%rowcount);         
    end loop;
    
end;


-- 문제3) 부서번호를 입력하여, 해당 부서에서 근무하는 사원의 사번, 사원명, 부서번호,부서명,지역명을 출력하시오.
-- DNO_RECORD 레코드를 생성하여 활용하시오.
-- 3가지의 반복문과 커서를 사용하시오.

-- 1번 방법: 입력 변수의 활용
declare
    type DNO_RECORD is record (
    eno emp.eno%type,
    ename emp.ename%type,
    dno emp.dno%type,
    dname dept.dname%type,
    loc dept.loc%type
    );
    
    r_dno DNO_RECORD;
    -- 입력변수
    v_dno number := &dno;
    
    cursor c1 is
    select eno, ename, e.dno, dname, loc
    from emp e ,dept d
    where e.dno = d.dno
    and e.dno = v_dno;

begin

    open c1;
    loop
        fetch c1 into r_dno;
        exit when c1%notfound;
        dbms_output.put_line(r.dno.eno ||'|'|| r_dno.ename ||'|'|| r_dno.dno ||'|'|| r_dno.dname ||'|'|| r_dno.loc);
    end loop;
        dbms_output.put_line(v_dno || '부서의 사원수:' || c1%rowcount);
    close c1;

end;
/

-- 2번 방법: 입력 변수와 커서의 활용
declare
    type DNO_RECORD is record (
    eno emp.eno%type,
    ename emp.ename%type,
    dno emp.dno%type,
    dname dept.dname%type,
    loc dept.loc%type
    );
    
    r_dno DNO_RECORD;
    v_dno number;
    v_cnt number;
    cursor c1(e_dno emp.eno%type) is
    select eno, ename, e.dno, dname, loc
    from emp e ,dept d
    where e.dno = d.dno
    and e.dno = e_dno;

begin
    /*
    -- 부서번호 입력
    v_dno := &dno;
    open c1(v_dno);
    loop
        fetch c1 into r_dno;
        exit when c1%notfound;
        dbms_output.put_line(r.dno.eno ||'|'|| r_dno.ename ||'|'|| r_dno.dno ||'|'|| r_dno.dname ||'|'|| r_dno.loc);
    end loop;
        dbms_output.put_line(v_dno || '부서의 사원수:' || c1%rowcount);
    close c1;
    */
    
    v_dno := &dno;
    for r_dno in c1(v_dno) loop
    v_cnt := v_cnt +1;
        dbms_output.put_line(r.dno.eno ||'|'|| r_dno.ename ||'|'|| r_dno.dno ||'|'|| r_dno.dname ||'|'|| r_dno.loc);
    end loop;
        dbms_output.put_line(v_dno || '부서의 사원수:' || v_cnt);
end;
/

-- 문제4) 업무를 입력하여, 업무별로 업무, 인원수, 총연봉, 평균연봉, 최고연봉,최저연봉을 출력하시오.
-- JOB_RECORD 레코드를 생성하여 활용하시오.
-- 존재하지 않는 업무를 입력했을 경우에 대한 예외처리를 하시오.
-- 3가지 반복문과 커서를 활용하시오.

declare
    type JOB_RECORD is record (
    job emp.job%type,
    sum emp.salary%type,
    avg number(7,1),
    max emp.salary%type,
    min emp.salary%type,
    cnt number
    );
    
    r_job JOB_RECORD;
    v_job emp.job%type;
    
    cursor c1(c_job emp.job%type) is
    select job,count(*) cnt,sum(salary) sum,round(avg(salary),2) avg, max(salary) max, min(salary) min
    from emp
    group by job
    having job = c_job;
    -- 사용자 정의 예외처리 
    not_found_job_exception exception;
begin
    
    -- basic loop
    v_job := '&job';
    
    open c1(v_job);
    loop
        fetch c1 into r_job;
        exit when c1%notfound;
        if c1%notfound then 
            raise not_found_job_exception;
        end if;
        dbms_output.put_line(r_job.job ||'|'||  r_job.cnt ||'|'|| r_job.sum ||'|'|| r_job.avg ||'|'|| r_job.max ||'|'|| r_job.min);
    end loop;
    close c1;
    
    -- while loop
    /*
    open c1(v_job);
    while c1%isopen loop
        fetch c1 into r_job;
        if c1%found then
            dbms_output.put_line(r_job.job ||'|'|| r_job.cnt||'|'||r_job.sum ||'|'|| r_job.avg ||'|'|| r_job.max ||'|'|| r_job.min);
        elsif c1%notfound then   
            close c1;
        end if;       
    end loop;
    */
    -- for loop
    /*
    open c1(v_job);
    fetch c1 into r_job;
    if c1%notfound then 
        raise not_found_job_exception;
    end if;
    close c1;
    for r_job in c1(v_job) loop
        dbms_output.put_line(r_job.job ||'|'|| r_job.cnt ||'|'|| r_job.sum ||'|'|| r_job.avg ||'|'|| r_job.max ||'|'|| r_job.min);
    end loop;
    */
exception    
    when not_found_job_exception then dbms_output.put_line(v_job || '그런 부서는 찾을 수 없습니다.');
end;
/

-- 문제5) 입사년도를 입력하여, 입사년도별로 사원의 사번,사원명,업무,입사일,부서번호,부서명,지역명을 출력하시오.
-- DATE_RECORD 레코드를 생성하여 활용하시오.
-- 입력한 입사년도에 해당하는 사원이 없을 때는 예외 처리를 하시오.
-- 3가지 반복문과 커서를 활용하시오.

declare
    type DATE_RECORD is record (
        eno emp.eno%type,
        ename emp.ename%type,
        job emp.job%type,
        hiredate emp.hiredate%type,
        dno emp.dno%type,
        dname dept.dname%type,
        loc dept.loc%type
    );
    -- 레코드 변수
    r_date DATE_RECORD;
    
    -- 입력 변수
    v_year varchar2(2);
    
    v_cnt number;
    cursor c1(c_year varchar2) is
    select eno, ename, job, hiredate, e.dno, dname, loc
    from emp e ,dept d
    where e.dno = d.dno
    and substr(hiredate,1,2) = c_year;
    -- 예외처리
    not_found_date_exception exception;
    
begin
    -- basic loop
    v_year := '&year';
    /*
    open c1(v_year);
    fetch c1 into r_date;
    if c1%notfound then 
            raise not_found_date_exception;
    end if;
    close c1;
    
    open c1(v_year);
    loop
        fetch c1 into r_date;
        exit when c1%notfound;
        
        dbms_output.put_line(r_date.eno||'|'||r_date.ename||'|'||r_date.job||'|'||r_date.hiredate||'|'||r_date.dno||'|'||r_date.dname||'|'||r_date.loc);
    end loop;
    close c1;
   */
    -- while loop
    
    open c1(v_year);
    while c1%isopen loop
        fetch c1 into r_date;
        if c1%found then
            dbms_output.put_line(r_date.eno||'|'||r_date.ename||'|'||r_date.job||'|'||r_date.hiredate||'|'||r_date.dno||'|'||r_date.dname||'|'||r_date.loc);
        elsif c1%notfound then   
            close c1;
        end if;       
    end loop;
    
    -- for loop
    /*
    open c1(v_year);
    fetch c1 into r_date;
    if c1%notfound then 
        raise not_found_date_exception;
    end if;
    close c1;
    for r_date in c1(v_date) loop
        dbms_output.put_line(r_date.eno||'|'||r_date.ename||'|'||r_date.job||'|'||r_date.hiredate||'|'||r_date.dno||'|'||r_date.dname||'|'||r_date.loc);
    end loop;
    */
exception 
    when not_found_date_exception then dbms_output.put_line(v_year || '년도 입사일과 일치하는 사원이 없습니다.');
    
end;
/



























































