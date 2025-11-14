select * from user_tables;
select * from emp;
select * from dept;

-- ★ 데이터를 추가할 때 다른 테이블의 데이터를 추가하는 방법
-- 서브쿼리 사용, as는 사용하지 않음

insert into emp select * from employee;
select * from emp;
select * from dept;

-- turncate 명령 -> DDL 명령
-- commit을 사용하지 않아도 됨
-- 되돌릴 수가 없다.
truncate table emp;
desc emp;
select * from emp;

-- delete 명령 -> DML 명령
-- commit을 사용해야 최종 확정
-- commit을 사용하기 전에는 되돌릴 수 있음.
delete from dept;
commit;
select * from dept;

drop table emp;
drop table dept;

-- < commit, rollback, save point 활용 예제 >
create table emp(
eno number(4),
ename varchar2(14),
job varchar2(13),
salary number(7,2)
);

create table dept


-- 트랜잭션 확인
insert into emp values(1000, 'KIM', 'CLERK', 1000);
insert into emp values(2000, 'LEE', 'MANAGER', 3000);
-- commit 최종확정
commit;
select * from emp;

-- save point 지정
savepoint spl;
insert into emp values(3000, 'PARK', 'ANALYST', 2500);

rollback spl;

select * from emp;


--#############################################################################
-- 사용자 테이블 정보 확인
select * from user_tables;
select table_name from user_tables;

-- 사용자와 권한을 부여받은 테이블 정보 확인

select * from all_tables;

-- DBA만 접근가능한 테이블의 정보 확인
select * from dba_tables;

drop table emp;
drop table dept;
select * from user_tables;
-- ############################################################################
-- [ 1.not null 제약조건 확인 ]
drop table emp;

create table emp(
eno number(4) not null,
ename varchar2(10) not null,
job varchar2(9),
salary number(7,2)
);

desc emp;
select * from emp;

-- 데이터 추가 -> 성공
insert into emp(eno, ename) values(1000, 'KIM');
commit;
select * from emp;

-- 데이터 추가 ->실패, ename의 대한 not null 제약조건 위배
-- ORA-01400: cannot insert NULL into ("HM01"."EMP"."ENAME")
insert into emp(eno, job) values(2000, 'MANAGER');

-- 데이터 추가 -> 성공
insert into emp(eno, ename) values(1000, 'LEE');
commit;
select * from emp;

-- 데이터 추가 -> 실패, eno의 not null 제약조건 위배
-- ORA-01400: cannot insert NULL into ("HM01"."EMP"."ENO")
insert into emp(ename, job, salary) values('PARK', 'CLERK', 3000);

-- [ 2. unique 제약조건 ]
create table emp2(
eno number(4) unique,
ename varchar2(10) not null,
job varchar2(9),
salary number(7,2)
);

desc emp2;
select * from emp2;

-- 데이터 추가 -> 성공
insert into emp2(eno, ename) values(1000, 'KIM');
commit;
select * from emp2;

-- 데이터 추가 -> 실패, eno의 unique 제약조건을 위배
-- ORA-00001: unique constraint (HM01.SYS_C007007) violated
insert into emp2(eno, ename) values(1000, 'LEE');

-- 데이터 추가 -> 성공, null은 unique 속성을 만족함
insert into emp2(ename, job) values('CHOI', 'SALESMAN');
commit;
select * from emp2;

-- 데이터 추가 -> 성공, null은 unique 속성을 만족함
insert into emp2(ename, salary) values('PARK', 3000);
commit;
select * from emp2;

-- [ 3. primary key 제약조건 ]
-- not null, unique 제약조건을 모두 만족함.
create table emp3(
eno number(4) primary key,
ename varchar2(10) not null,
job varchar2(9),
salary number(7,2)
);

desc emp3;
select * from emp3;

-- 데이터 추가 -> 성공
insert into emp3(eno, ename) values(1000, 'KING');
commit;
select * from emp3;

-- 데이터 추가 -> 실패, eno의 primary key의 not null 제약조건을 위배
-- ORA-01400: cannot insert NULL into ("HM01"."EMP3"."ENO")
insert into emp3(ename, job) values('LEE', 'ANALYST');

-- 데이터 추가 -> 실패, eno의 primary key의 unique 제약조건을 위배
-- ORA-00001: unique constraint (HM01.SYS_C007009) violated
insert into emp3(eno, ename) values(1000, 'LEE');

-- 데이터 추가 -> 실패, eno의 primary key의 not null 제약조건을 위배
-- ORA-01400: cannot insert NULL into ("HM01"."EMP3"."ENO")
insert into emp3(eno, ename) values(null, 'PARK');

drop table emp;
drop table emp2;
drop table emp3;
-- [ 4. foreign key 제약조건 ]
-- 부모 테이블: 참조가 되는 테이블, dept 테이블
-- 자식 테이블: 참조를 하는 테이블, emp 테이블
-- 1. 부모 테이블을 먼저 생성해야 한다.
-- 2. 부모 테이블에서 참조를 되는 컬럼은 반드시 primary key가 되어야 한다.

-- < 테이블 생성 순서 >
-- 1. 부모 테이블인 dept 테이블 생성
create table dept (
dno number(2) primary key,
dname varchar2(14),
loc varchar2(13)
);

desc dept;
select * from dept;

-- 2. 자식 테이블이 emp 테이블 생성
-- emp 테이블 dno가 dept 테이블의 dno를 참조하도록 생성(foreign key 설정)
create table emp (
eno number (4) primary key,
ename varchar2(10) not null,
job varchar2(9),
salary number(7,2),
dno number(2) references dept
);

desc emp;
select * from emp;

-- 3. 부모 테이블에 데이터 추가
insert into dept values(10, 'ACCOUNTING', 'NEW YORK');
insert into dept values(20, 'RESEARCH', 'DALLAS');
insert into dept values(30, 'SALSE', 'CHICAGO');
insert into dept values(40, 'OPERATIONS', 'BOSTON');
commit;
select * from dept;

-- 4. 자식 테이블에 데이터 추가 -> foreign key 제약조건을 확인
-- 데이터 추가 -> 성공, FK인 dno는 null을 허용, dno에 not null을 설정하지 않았기 때문
insert into emp(eno, ename) values(1000, 'KIM');
commit;
select * from emp;

-- 데이터 추가 -> 성공, FK인 dno는 null을 허용, dno에 not null을 설정하지 않았기 때문
insert into emp(eno, ename) values(2000, 'LEE');
commit;
select * from emp;

-- 데이터 추가 -> 성공, dept 테이블의 dno 컬럼에 10번 부서가 존재하기 때문
insert into emp(eno, ename, dno) values(3000, 'PARK', 10);
commit;
select * from emp;

-- 데이터 추가 -> 실패, dept 테이블의 dno 컬럼에는 50번 부서가 없기 때문
-- ORA-02291: integrity constraint (HM01.SYS_C007013) violated - parent key not found
insert into emp(eno, ename, dno) values(4000, 'CHOI', 50);

-- 데이터 추가
insert into emp(eno, ename, dno) values(5000, 'JUNG', 10);
insert into emp(eno, ename, dno) values(6000, 'HONG', 20);
insert into emp(eno, ename, dno) values(7000, 'PARK', 30);
insert into emp(eno, ename, dno) values(8000, 'HAN', 40);

commit;
select * from emp;

-- dept 테이블에서 40번 부서 삭제 -> 실패, dept 테이블의 dno가 40번인 컴럼을 emp 테이블에서 참조하고 있는 데이터가 있기 때문
-- ORA-02292: integrity constraint (HM01.SYS_C007013) violated - child record found
delete from dept
where dno = 40;

-- 해결책 1번
-- 1. 자식 테이블에서 40번 부서를 가진 데이터를 먼저 삭제하고, 부모 테이블의 40번 부서를 삭제하면 됨.
delete from emp where dno = 40;
commit;
delete from dept
where dno = 40;
commit;
select * from emp;
select * from dept;

-- 2. 부모 테이블의 30번 부서를 삭제할 때, 자식 테이블의 40번 부서를 가진 데이터를 강제로 함께 삭제하도록 하면 됨.
-- 차후 다시 설명하도록 함.
-- ORA-02292: integrity constraint (HM01.SYS_C007013) violated - child record found
delete from dept where dno = 30;

-- [ 5. check 제약조건 ]
create table emp2 (
eno number(4) primary key,
ename varchar2(10) not null,
job varchar2(9) check(job in ('CLERK', 'MANAGER', 'SALESMAN', 'ANALYST')),
salary number(7,2) check(salary between 1000 and 3000)
);

desc emp2;
select * from emp2;

-- 데이터 추가
insert into emp2 values(1000, 'KIM', 'CLERK', 2000);
select * from emp2;
commit;

-- 데이터 추가 -> 실패, job의 check 제약조건을 위배
-- ORA-02290: check constraint (HM01.SYS_C007015) violated
insert into emp2 values(2000, 'LEE', 'PRESIDENT', 3000);

-- 데이터 추가 -> 실패, salary의 check 제약조건을 위배
-- ORA-02290: check constraint (HM01.SYS_C007016) violated
insert into emp2 values(3000, 'PARK', 'MANAGER', 5000);

-- 제약조건 확인
select * from user_constraints;
select table_name, constraint_name, constraint_type, search_condition, status from user_constraints;

-- ############################################################################
select table_name from user_tables;
drop table dept;

-- ★★★★★
-- [ 테이블 생성하는 방법 (제약조건과 제약조건명을 포함) ]
-- 1.
-- 부모 테이블
create table dept (
dno number(2) constraint dept_dno_pk primary key,
dname varchar2(14),
loc varchar2(13)
);

drop table emp;
-- 자식 테이블
-- 1.컬럼 레벨로 작성

create table emp(
eno number(4) constraint emp_eno_pk primary key,
ename varchar2(10) constraint emp_ename_nn not null,
job varchar2(9) constraint emp_job_c check(job in ('SALESMAN','CLERK','ANALYST','MANAGER')),
salary number(7,2) constraint emp_salary_c check (salary between 1000 and 5000),
dno number(2) constraint emp_dno_nn not null constraint emp_dno_fk references dept(dno)
);

-- 2. 테이블 레벨로 작성
-- not null 제약조건은 컬럼 레벨만 사용 가능
-- 실무에서 더 많이 사용되는 방법
create table emp(
eno number(4),
ename varchar2(10) constraint emp_ename_nn not null,
job varchar2(9),
salary number(7,2),
dno number(2) constraint emp_dno_nn not null,
-- 테이블 레벨
constraint emp_eno_pk primary key(eno),
constraint emp_job_c check(job in ('SALESMAN','CLERK','ANALYST','MANAGER')),
constraint emp_salary_c check (salary between 1000 and 5000),
constraint emp_dno_fk foreign key(dno) references dept(dno)
);

select * from user_constraints where table_name in('EMP', 'DEPT');

-- < 외래키에 on update cascade, on delete cascade 속성을 추가하여 테이블 생성>
-- 삭제할 때는 자식 테이블을 먼저 삭제하고, 부모 테이블을 삭제할 것.
drop table emp;
drop table dept;

-- 생성할 때는 부모 테이블을 먼저 생성하고, 자식 테이블을 생성할 것.
-- 부모 테이블 생성
create table dept(
dno number(2),
dname varchar2(14),
loc varchar2(13),
-- 테이블 레벨
constraint dept_dno_pk primary key(dno)
);

-- 자식 테이블 생성
create table emp(
eno number(4),
ename varchar2(10) constraint emp_ename_nn not null,
job varchar2(9),
salary number(7,2),
dno number(2) constraint emp_dno_nn not null,
-- 테이블 레벨
constraint emp_eno_pk primary key(eno),
constraint emp_job_c check (job in('CLERK','SALESMAN','ANALYST', 'MANAGER')),
constraint emp_salary_c check (salary between 1000 and 5000),
constraint emp_dno_fk foreign key(dno) references dept(dno) on delete cascade
);

select * from user_constraints where table_name in ('EMP', 'DEPT');

-- on delete cascade 옵션 확인
-- dept 테이블에 데이터 추가
insert into dept values(10, 'ACCOUNTING', 'NEW YORK');
insert into dept values(20, 'RESEARCH', 'DALLAS');
insert into dept values(30, 'SALES', 'CHICAGO');
insert into dept values(40, 'OPERATIONS', 'BOSTON');
commit;
select * from dept;

-- emp 테이블에 데이터 추가
insert into emp values(1000, 'KIM', 'CLERK', 3000, 10);
insert into emp values(2000, 'LEE', 'ANALYST', 2000, 20);
insert into emp values(3000, 'KANG', 'SALESMAN', 4000, 30);
insert into emp values(4000, 'KOO', 'MANAGER', 5000, 40);
commit;
select * from emp;

-- on delete cascade 속성을 검증
-- 부모 테이블의 데이터가 삭제 되었을 때, 자식 테이블의 데이터도 함께 삭제됨
-- dept 테이블의 40번 부서를 삭제하였을 때, 자동으로 emp 테이블에도 40번 부서에서 근무하는 사원의 데이터가 삭제됨. 
delete from dept
where dno = 40;

select * from dept;
select * from emp;


-- 추가 속성: default 속성
-- 컬럼의 값을 생략할 때, 기본으로 설정되는 값

drop table emp;
drop table dept;

create table emp(
eno number(4) constraint emp_eno_pk primary key,
ename varchar2(10) constraint emp_ename_nn not null,
job varchar2(9) default 'CLERK',
salary number(7,2) default 3000
);

desc emp;
select * from emp;

select * from user_constraints where table_name in ('EMP','DEPT');

-- 데이터 추가
insert into emp values(1000, 'KIM', 'SALESMAN', 4000);
commit;
select * from emp;

-- 데이터 추가 -> job과 salary에 default값이 추가됨.
insert into emp(eno, ename) values(2000, 'LEE');
commit;
select * from emp;

-- 제약조건 확인
select * from user_constraints where table_name in ('EMP','DEPT');

-- default 확인
select * from user_tab_columns;
select table_name, column_name, data_type, data_default from user_tab_columns;

-- < 테이블 생성과 제약조건 확인 학습 >
drop table dept;
drop table emp;

-- dept 테이블 생성
create table dept(
dno number(2),
dname varchar2(14),
loc varchar2(13),

-- 테이블 레벨
constraint dept_dno_pk primary key(dno),
constraint dept_dname_u unique(dname),
constraint dept_loc_c check(loc in('서울','인천','부천','일산','구리','성남'))
);

create table emp(
eno number(4),
ename varchar2(10),
job varchar2(9),
hiredate date default sysdate,
salary number(7,2), 
dno number(2) constraint emp_dno_nn not null,

-- 테이블 레벨
constraint emp_eno_pk primary key(eno),
constraint emp_ename_u unique(ename),
constraint emp_job_c check(job in('사원','대리','과장','부장','차장')),
constraint emp_salary_c check(salary between 3000 and 6000),
constraint emp_dno_fk foreign key(dno) references dept(dno)
);

desc dept;
desc emp;

select * from dept;
select * from emp;

-- 3. 테이블의 제약조건 , default 확인
select * from user_constraints where table_name in ('EMP','DEPT');
select * from user_tab_columns where table_name in ('EMP', 'DEPT');

-- 4. dept 테이블에 데이터 추가 , 제약조건 확인

insert into dept values(10, 'ACCOUNTING', '서울');
insert into dept values(20, 'RESEARCH', '인천');
insert into dept values(30, 'SALES', '부천');
insert into dept values(40, 'OPERATIONS', '일산');
insert into dept values(50, 'MAKETING', '구리');
commit;

select * from dept;

-- 제약조건 검증
ORA-01400: cannot insert NULL into ("HM01"."DEPT"."DNO")
insert into dept(dname, loc) values('INFO','성남');

-- ORA-00001: unique constraint (HM01.DEPT_DNO_PK) violated
insert into dept values(10, 'INFO', '성남');

-- ORA-00001: unique constraint (HM01.DEPT_DNAME_U) violated
insert into dept values(60, 'SALES', '성남');

-- ORA-02290: check constraint (HM01.DEPT_LOC_C) violated
insert into dept values(60, 'INFO', '제주');


-- 5. emp 테이블에 데이터 추가, 제약조건 확인

insert into emp values(1000, 'KIM', '사원', sysdate, 3000, 10);
insert into emp values(1100, 'LEE', '대리', sysdate, 4000, 20);
insert into emp values(1200, 'PARK', '과장', sysdate, 5000, 30);
insert into emp values(1300, 'CHOI', '부장', sysdate, 6000, 40);
insert into emp values(1400, 'JUNG', '차장', sysdate, 5500, 50);
commit;
select * from emp;

-- 제약조건 검증
-- SQL 오류: ORA-01400: cannot insert NULL into ("HM01"."EMP"."ENO")
insert into emp values(null, 'KANG', '사원', sysdate, 3500, 10);

-- ORA-00001: unique constraint (HM01.EMP_ENO_PK) violated
insert into emp values(1000, 'KANG', '대리', sysdate, 4500, 20);

-- ORA-00001: unique constraint (HM01.EMP_ENAME_U) violated
insert into emp values(2000, 'KIM', '사원', sysdate, 3000, 30);

-- ORA-02290: check constraint (HM01.EMP_JOB_C) violated
insert into emp values(2000, 'KANG', '사장', sysdate, 3500, 10);

-- hiredate 컬럼의 default 값 확인
insert into emp(eno, ename, job, salary, dno) values(3000, 'HONG', '사원', 3300, 30);
commit;
select * from emp;

-- ORA-02290: check constraint (HM01.EMP_SALARY_C) violated
insert into emp values(4000, 'CHUCK', '이사', sysdate, 7000, 10);

-- ORA-01400: cannot insert NULL into ("HM01"."EMP"."DNO")
insert into emp(eno, ename, job, salary) values(4000, 'JANG', '사원', 4400);

-- 참조 무결성
-- ORA-02291: integrity constraint (HM01.EMP_DNO_FK) violated - parent key not found

insert into emp values(4000, 'JANG', '사원', sysdate,5000, 60);

-- ############################################################################
-- [ 제약조건의 변경 ]

create table emp as select * from employee;
create table dept as select * from department;

-- 제약조건 확인 - 테이블 복제는 제약조건은 복사되지 않음.
select * from user_constraints where table_name in ('EMPLOYEE', 'DEPARTMENT');
select * from user_constraints where table_name in ('EMP', 'DEPT');
-- 디폴트값 확인
select * from user_tab_columns where table_name in ('EMPLOYEE', 'DEPARTMENT');
select * from user_tab_columns where table_name in ('EMP', 'DEPT');

-- [1. 제약조건의 확인 ]

/*
1. dept 테이블에 dno 컬럼에 primary key 제약조건 추가
2. emp 테이블에 eno 컬럼에 primary key 제약조건 추가
3. emp 테이블에 dno 컬럼에 not null 제약조건 추가
4. emp 테이블에 dno 컬럼에 foreign key 제약조건 추가
*/

-- 1. dept.dno에 primary key 추가 -> 성공
alter table dept
add constraint dept_dno_pk primary key(dno);

alter table dept
modify dno constraint dept_dno_pk primary key;

-- 2-1. dept.dname not null 제약조건 추가 -> 실패
-- not null 제약조건은 add contraint 로는 추가할 수 없음
-- ORA-00904: : invalid identifier
alter table dept
add constraint dept_dname_nn not null(dname); -- error 발생

-- 2-2. dept.dname not null 제약조건 추가 -> 성공
-- modify 절로 변경해 주어야 함
alter table dept
modify dname constraint dept_dname_nn not null;

-- 3. dept.dname unique 제약조건 추가 -> 성공
alter table dept
add constraint dept_dname_u unique(dname);

alter table dept
modify dname constraint dept_dname_u unique;

-- 4. dept.loc not null 제약조건 추가 -> 성공
alter table dept
modify loc constraint dept_loc_nn not null;


-- 5. emp.eno에 primary 제약조건 추가 -> 성공
alter table emp
add constraint emp_eno_pk primary key(eno);

alter table emp
modify eno constraint emp_eno_pk primary key;

-- 6. emp.ename에 not null 제약조건 추가 -> 성공
alter table emp
modify ename constraint emp_ename_nn not null;



-- 7. emp.job에 check 제약조건 추가
alter table emp
add constraint emp_job_c check(job in('CLERK', 'MANAGER', 'SALESMAN', 'ANALYST', 'PRESIDENT'));

alter table emp
modify job constraint emp_job_c check(job in('CLERK','MANAGER','SALESMAN','ANALYST','PRESIDENT'));

-- 8. emp.salary check 제약조건 추가 -> 실패
-- 테이블이 존재하는 것이 제약조건의 범위를 벗어나기 때문에 발생하는 오류
-- ORA-02293: cannot validate (HM01.EMP_SALARY_C) - check constraint violated
alter table emp
add constraint emp_salary_c check (salary between 1000 and 5000);

alter table emp
add constraint emp_salary_c check (salary between 800 and 5000);

-- 9. emp.dno not null 제약조건 추가
alter table emp
modify dno constraint emp_dno_nn not null;

-- 10. emp.dno에 foreign key 제약조건 추가
alter table emp
add constraint emp_dno_fk foreign key(dno) references dept(dno);

-- 11. emp.hiredate에 sysdate 디폴트값 추가
alter table emp
modify hiredate default sysdate;


-- [ 2. 제약조건의 삭제 ]
-- 주의: 참조 무결성의 삭제는 항상 자식 테이블의 컬럼부터 삭제함.
-- 1. emp.eno의 primary key를 삭제
-- 1번 방법: 제약조건으로 삭제(primary key)
-- ORA-02273: this unique/primary key is referenced by some foreign keys
-- 부모 테이블 primary key를 먼저 삭제하는 것은 에러가 발생 -> 부모 테이블을 참조하는 자식 테이블이 존재하여 안됨.
alter table emp
drop primary key;

-- 2번 방법: 제약조건명으로 삭제 -> 권장
alter table emp
drop constraint emp_eno_pk;

-- 2. emp.ename not null을 삭제 ->
-- 1번 방법: 제약조건명으로 삭제
alter table emp
drop constraint emp_ename_nn;

-- 2번 방법: not null을 -> null로 변경
alter table emp
modify ename constraint emp_ename_nn null;

-- 3. emp.job check 제약조건을 삭제
alter table emp
drop constraint emp_job_c;

-- 4. emp.salary check 제약조건을 삭제
alter table emp
drop constraint emp_salary_c;

-- 5. emp.dno not null 제약조건을 삭제
-- 1번 방법: 제약조건명으로 삭제
alter table emp
drop constraint emp_dno_nn;

-- 2번 방법: not null 에서 null로 변경
alter table emp
modify dno constraint emp_dno_nn null; 

-- 6. emp.dno의 foreign key를 삭제
alter table emp
drop constraint emp_dno_fk;

-- 2-1. dept.dno의 primary key를 삭제
-- 1번 방법: 제약조건으로 삭제
alter table dept
drop primary key;
-- 2번 방법: 제약조건명으로 삭제
alter table dept
drop constraint dept_dno_pk;

-- 2-2. dept.dname의 unique를 삭제
alter table dept
drop constraint dept_dname_u;

-- 2-3. dept.dname의 not null 삭제
alter table dept
drop constraint dept_dname_nn;

-- 2-4. dept.loc 삭제
alter table dept
drop constraint dept_loc_nn;

-- 만약, 강제로 참조하는 자식 테이블의 제약조건까지 함께 제거하고자 한다면, cascade 명령을 사용함.
-- cascade: 관련된 제약조건도 함께 제거함.
-- dept 테이블의 dno 컬럼의 primary key 제약조건을 삭제하면, emp 테이블의 dno의 foreign key 제약 조건도 함께 삭제됨. 
-- cascade 명령은 주의해서 사용할 것.
alter table dept
drop primary key cascade;

select * from user_tab_columns where table_name in ('EMP');
select * from user_constraints where table_name in ('EMP', 'DEPT'); -- 제약조건 확인

























































