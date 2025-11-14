-- [ Insert Trigger ]
-- 문제1) 부서 테이블에 데이터를 추가할 때, 자동으로 부서 백업 테이블에도 데이터를 저장하는 트리거를 생성하고, 사용하시오.
-- 원본 테이블: dept_origin
-- 백업 테이블: dept_backup

-- 원본 테이블 생성 : 데이터가 있음
create table dept_origin as select * from dept;

-- 백업 테이블 생성 : 데이터가 없음
create table dept_backup as select * from dept where 0 = 1;
select * from dept_backup;

-- 1. 트리거 생성
create or replace trigger trg_dept01
    after insert    -- 이벤트의 발생시점, 이벤트 종류
    on dept_origin  -- 이벤트의 대상 테이블
    for each row    -- 행 레벨 트리거 (행마다 발생)
begin
    dbms_output.put_line('----INSERT TRIGGER 발생 ----');
    insert into dept_backup values(:new.dno, :new.dname, :new.loc);
end;
/

-- 트리거의 정보 확인
select * from user_procedures;
select * from user_triggers;
select * from user_triggers where trigger_name = 'TRG_DEPT01';

-- 트리거의 내용 확인
select * from user_source where name = 'TRG_DEPT01';

-- 트리거 삭제
drop trigger trg_dept01;

-- 트리거 동작 확인
insert into dept_origin values(50, 'INFO', 'SEOUL');
insert into dept_origin values(60, 'TF', 'PUSAN');
insert into dept_origin values(70, 'LOL', 'DAEJEON');
select * from dept_origin;
select * from dept_backup;
commit;

-- 문제2) 부서 테이블에서 내용을 삭제했을 때, 백업 테이블에서도 자동으로 삭제되는 트리거를 생성하고, 확인하고, 사용하시오. 
-- 원본 테이블: dept_origin
-- 백업 테이블: dept_backup
-- 트리거명: trg_dept02

create or replace trigger trg_dept02
    after delete
    on dept_origin
    for each row
begin
    dbms_output.put_line('---- Delete Trigger (1) ----');
    delete from dept_backup where dno = :old.dno;
end;
/

select * from user_source where name = 'TRG_DEPT02';
select * from user_triggers where trigger_name = 'TRG_DEPT02';

-- 트리거 실행
delete from dept_origin where dno = 50;

select * from dept_origin;
select * from dept_backup;
commit;

-- [ Trigger update ]
-- 문제3) 부서 테이블의 내용을 수정했을 때, 백업 테이블의 내용도 자동으로 수정이 되도록 하는 트리거를 생성하고, 확인하고, 사용하시오.
-- 부서번호에 대해서 부서명과 지역명을 수정하도록 하시오.
-- 원본 테이블: dept_origin
-- 백업 테이블: dept_backup
-- 트리거명: trg_dept03

create or replace trigger trg_dept03
    after update
    on dept_origin
    for each row
begin
    dbms_output.put_line('---- Update Trigger (1) ----');
    update dept_backup
    set dname = :new.dname, loc = :new.loc 
    where dno = :old.dno;
end;
/

-- 트리거 정보와 내용 확인
select * from user_source where name = 'TRG_DEPT03';
select * from user_triggers where trigger_name = 'TRG_DEPT03';

-- 트리거 동작 확인
update dept_origin 
set dname = 'SALES', loc = 'JEJU'
where dno = 60;

-- 원본, 백업테이블 확인
select * from dept_origin;
select * from dept_backup;
commit;

-- 문제4) 부서 테이블에서 데이터를 삭제했을 때, 백업 테이블에 데이터를 추가하는 트리거를 생성하고, 확인하고, 사용하시오.
-- 원본 테이블: dept_origin
-- 백업 테이블: dept_backup
-- 트리거명: trg_dept04

create or replace trigger trg_dept04
    after delete on dept_origin for each row
begin
    dbms_output.put_line('---- Delete Trigger (2) ----');
    insert into dept_backup values(:old.dno, :old.dname, :old.loc);
end;
/

-- 트리거 정보와 내용 확인
select * from user_source where name = 'TRG_DEPT04';
select * from user_triggers where trigger_name = 'TRG_DEPT04';

-- 트리거 동작 확인
delete from dept_origin where dno = 10;

-- 원본, 백업 테이블 확인
select * from dept_origin;
select * from dept_backup;

-- ★★★★★
-- < 트리거를 사용할 때 주의할 점 >
-- 주의할 점: 트리거를 실행할 때, 대상 테이블이 같고, 같은 DML일 때는 해당하는 모든 트리거가 순차적으로 실행됨.
-- 해결책: 지금 사용하는 트리거를 제외한 모든 트리거를 비활성화 상태로 만들어 놓고, 새로운 트리거를 실행하면 됨.
-- 테스트가 끝나고 난 후에, 다시 원래의 활성화 상태로 되돌려 놓으면 됨.

-- trg_dept04의 delete 트리거를 실행하기 위해서, trg_dept02의 delete 트리거를 비활성화함
-- 트리거 비활성화
alter trigger trg_dept02 disable;
select * from user_triggers;

-- 트리거 동작 재확인
delete from dept_origin where dno = 20;

-- 원본, 백업 테이블 확인
select * from dept_origin;
select * from dept_backup;
commit;

-- [ update trigger 발생 ]
-- 문제5) 부서 테이블의 내용을 변경했을 때, 변경되기 이전의 내용을 백업테이블에 저장하는 트리거를 생성하고, 확인하고, 사용하시오.
-- 대상 테이블과 DML 트리거가 동일할 때, 발생하는 문제점을 해결하시오.
-- 원본 테이블: dept_origin
-- 백업 테이블: dept_backup
-- 트리거명: trg_dept05
create or replace trigger trg_dept05
    after update
    on dept_origin
    for each row

begin
    dbms_output.put_line('---- Update Trigger (2) ----');
    insert into dept_backup values(:old.dno, :old.dname, :old.loc);
end;
/
-- trg_dept05 update 트리거를 실행하기 위해서, trg_dept03 트리거를 비활성화함.
alter trigger trg_dept03 disable;

-- 트리거 정보와 내용 확인
select * from user_source where name = 'TRG_DEPT05';
select * from user_triggers where trigger_name = 'TRG_DEPT05';


update dept_origin
set dname = 'INTERN', loc = 'SEJONG'
where dno = 30;

select * from dept_origin;
select * from dept_backup;

commit;

-- ###########################################################################
-- < 하나의 대상테이블에서 여러 개의 트리거가 발생할 때의 처리법 >
-- 문제6) 부서테이블에 insert, update, delete를 할 때, 트리거가 동작할 수 있도록 아래의 트리거를 작성하시오.
-- insert 트리거: 부서 테이블에 데이터를 추가할 때, 백업 테이블에도 데이터를 추가한다.
-- update 트리거: 부서 테이블에서 부서번호에 따라 부서명과 지역명을 수정할 때, 백업 테이블에서도 수정한다.
-- delete 트리거: 부서 테이블에서 부서번호에 따라 데이터를 삭제할 때, 백업 테이블에서도 삭제한다.
-- 원본 테이블: dept_origin
-- 백업 테이블: dept_backup
-- 트리거명: trg_dept06
-- 모든 트리거를 비활성화 또는 활성화
alter table dept_origin disable all triggers;
alter table dept_origin enable all triggers;
select * from user_triggers;

-- 특정 트리거를 비활성화 또는 활성화
alter trigger trg_dept06 disable;
alter trigger trg_dept06 enable;

create or replace trigger trg_dept06
    after insert or update or delete
    on dept_origin
    for each row
    
    
begin
    if inserting then
        dbms_output.put_line('---- DEPT_ORIGIN 테이블에서 INSERT 작업이 발생 (3) ----');
        insert into dept_backup values (:new.dno, :new.dname, :new.loc);
    elsif updating then
        dbms_output.put_line('---- DEPT_ORIGIN 테이블에서 UPDATE 작업이 발생 Update Trigger (3) ----');
        update dept_backup
        set dname = :new.dname, loc = :new.loc 
        where dno = :new.dno;
    elsif deleting then
        dbms_output.put_line('---- DEPT_ORIGIN 테이블에서 DELETE 작업이 발생 (3) ----');
        delete from dept_backup where dno = :new.dno;
    end if;
end;
/

-- 트리거 정보와 내용 확인
select * from user_source where name = 'TRG_DEPT06';
select * from user_triggers where trigger_name = 'TRG_DEPT06';

-- 원본, 백업 테이블 정리
truncate table dept_origin;
truncate table dept_backup;

insert into dept_origin select * from dept;
select * from dept_origin;
select * from dept_backup;

-- 트리거 동작 확인 1 --> Insert Trigger 확인
insert into dept_origin values(50, 'MARKETING', 'ILSAN');

-- 트리거 동작 확인 1 --> Update Trigger 확인
update dept_origin set dname = 'TF', loc = 'SEOUL' where dno = 50;

-- 트리거 동작 확인 3 --> Delete Trigger 확인
delete dept_origin where dno = '50';


select * from dept_origin;
select * from dept_backup;

-- < 트리거 할 때 대상 테이블의 컬럼에 대한 조건을 추가할 때 방법 >
-- 문제7) 사원 테이블에서 연봉이 변경되었을 때, 변경 기록을 저장하는 트리거를 생성하고, 확인하고, 사용하시오.
-- 이 때, 트리거는 연봉이 800에서 5000(포함) 사이의 값으로만 변경할 수 있도록 설정하시오.
-- 원본 테이블: emp_origin
-- 변경 기록 테이블: emp_log
-- 컬럼명: eno, ename, job, dno, old_salary, new_salary, modifyed_date
-- 트리거명: trg_dept06

-- 원본 테이블 생성
create table emp_origin as select * from employee;
desc emp_origin;
select * from emp_origin;

-- 변경 기록 테이블 생성
create table emp_log(
eno number(4),
ename varchar2(14),
job varchar2(13),
dno number(2),
old_salary number(7,2),
new_salary number(7,2),
modified_date date default sysdate
);

desc emp_log;
select * from emp_log;

-- 트리거 생성
-- when절: 컬럼에 대한 조건을 추가할 때 사용함
-- 주의: when절에서는 old, new를 사용할 때 :을 붙이지 않는다.
create or replace trigger trg_emp01
    after update of salary
    on emp_origin
    for each row
    when (new.salary between 800 and 5000)

begin
    if updating then
        dbms_output.put_line('EMP_ORIGIN 테이블의 연봉이 변경되었습니다.');
        insert into emp_log values(:old.eno, :old.ename, :old.job, :old.dno, :old.salary, :new.salary, sysdate);
    end if;

end;
/

-- 트리거 정보와 내용 확인
select * from user_source where name = 'TRG_EMP01';
select * from user_triggers where trigger_name = 'TRG_EMP01';

-- 트리거 동작 확인 1 -> 트리거의 조건에 부합하므로, 트리거는 정상 동작함.
update emp_origin set salary = 1500 where eno = 7369;

-- 트리거 동작 확인 2 -> 트리거의 조건에 부합하지 않으므로, 트리거는 동작하지 않음.
update emp_origin set salary = 6000 where eno = 7839;


-- 원본, 기록 테이블 확인
select * from emp_origin where eno = 7839;
select * from emp_log;

delete from emp_log where old_salary = 4000;

-- ★ 중첩 트리거: 트리거가 또 다른 트리거를 작동하는 것
-- < 중첩 트리거를 적용한 예제 >
-- 문제8) 주문을 했을 때, 상품 테이블 재고 수량에서 주문한 수량만큼이 감소하는 트리거를 생성하고,
-- 배송 테이블에 주문한 수량이 추가되는 트리거를 생성하시오. 
-- 주문 테이블: order_tbl    컬럼: 주문번호(order_no), 주문 회원아이디(user_id), 주문 상품명(product_name), 주문한 상품 개수(order_amount)
-- 상품 테이블: product_tbl  컬럼: 물건명(product_name), 재고수량(amount)
-- 배송 테이블: delivery_tbl 컬럼: 배송번호(delivery_no), 배송상품명(product_name), 배송할 상품개수(amount)

-- 1. 테이블 설계
create table order_tbl (
order_no number,
user_id varchar2(5),
product_name varchar2(24),
order_amount number
);

create table product_tbl (
product_name varchar2(18),
amount number
);

create table delivery_tbl (
delivery_no number,
product_name varchar2(18),
amount number
);

-- 주문, 배송 테이블의 번호에서 사용할 시퀀스 생성
create sequence order_seq;
create sequence delivery_seq;

-- 상품 테이블에 데이터를 추가
insert into product_tbl values('사과',100);
insert into product_tbl values('배',100);
insert into product_tbl values('포토',100);
insert into product_tbl values('수박',100);
insert into product_tbl values('자두',100);

select * from product_tbl;
select * from order_tbl;
select * from delivery_tbl;


-- 중첩 트리거: 주문 테이블 추가 -> 상품 테이블 변경 -> 배송 테이블 추가
-- 트리거 생성 1: 주문 테이블에 데이터가 추가될 때, 상품 테이블에서 주문한 수량만큼 재고 수량이 줄어드는 트리거를 생성하시오.

-- 트리거 생성 2: 상품 테이블에 재고 수량이 변경될 때, 배송 테이블에 배송 데이터를 추가하는 트리거를 생성하시오.

create or replace trigger trg_order
    after insert on order_tbl for each row
begin
    dbms_output.put_line('1. TRG_ORDER 트리거를 실행합니다.');
    update product_tbl 
    set amount = amount - :new.order_amount 
    where product_name = :new.product_name;
    dbms_output.put_line('--- 상품 테이블이 재고 수량을 변경하였습니다. ---');
end;
/

create or replace trigger trg_product
    after update on product_tbl for each row
begin
    dbms_output.put_line('2. TRG_PRODUCT 트리거를 실행합니다.');
    insert into delivery_tbl values(delivery_seq.nextval, :new.product_name, :old.amount - :new.amount);
    dbms_output.put_line('--- 주문 테이블에 재고가 추가되었습니다. ---');
    
end;
/
-- 트리거 정보, 내용 확인
select * from user_triggers where trigger_name in ('TRG_ORDER', 'TRG_PRODUCT');
select * from user_source where name in ('TRG_ORDER', 'TRG_PRODUCT');

-- 트리거 동작 확인
-- 주문
insert into order_tbl values(order_seq.nextval, 'DOBY', '수박', 5);

-- 테이블 확인
select * from order_tbl;
select * from product_tbl;
select * from delivery_tbl;













































