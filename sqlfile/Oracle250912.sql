-- 사용자(계정) 확인-> DBA만 사용 가능
-- username: 사용자명, default_tablespace: 테이블 스페이스의 소유자명
select * from dba_users;

-- table space를 사용자가 사용할 수 있도록 하는 권한을 변경
alter user user01 default tablespace users quota unlimited on users;

-- 사용자가 부여받은 권한을 확인 -> 일반 사용자도 가능
select * from session_privs;

-- 사용자가 부여한 권한을 확인
/*
< user_tab_privs의 컬럼 >
- grantee: 권한을 부여받은 사용자
- owner: 소유자
- table_name: 테이블명
- grantor: 권한을 부여한 사용자
- privilege: 권한명
- granttable: YES/with grant option, NO/with grant option이 없음
*/
select * from user_tab_privs;

-- 사용자를 5명 생성, create session 부여, 테이블 스페이스 소유자 변경

--############################################################################
-- 1. 롤 권한 생성
create role role_test01;

-- 2. 롤에 권한 부여
grant select, insert on hm01.emp to roletest01;

-- 3. 사용자에게 롤 권한 부여
grant role_test01 to user01;

-- 4. 사용자에게 롤 권한 회수
revoke role_test01 from user01;

-- 5. 롤 권한 제거
drop role role_test01;

/*
< user_role_privs 컬럼 >
- username: 사용자명
- granted_role: 롤 이름
- admin_option: YES/생성한 롤, NO/부여받은 롤
*/

-- 부여받은 롤 권한, 생성한 롤 권한을 모두 확인
select * from user_role_privs;

/*
< role_tab_privs 컬럼 >
- role: 롤 이름
- owner: 소유자
- table_name: 테이블명
- privilege: 권한의 이름
- granttable: YES/with grant option NO/ with grant option이 없음
*/

-- 롤 안에 포함된 상세한 권한을 확인
select * from role_tab_privs where role like 'ROLE%' order by role;

-- 사용자 권한 확인
select * from user_tab_privs;

-- 사용자 동의어 확인
select * from user_synonyms;

-- 사용자와 권한을 부여받은 객체의 동의어 확인
select * from all_synonyms where synonym_name = 'H_E';

-- 모든 동의어 확인 (DBA가 사용)
select * from dba_synonyms where synonym_name = 'PD';

revoke insert, select on hm01.emp from user01;
revoke select on hm01.dept from public;

-- 사용자 권한 확인
select * from user_tab_privs;

-- 사용자 삭제
drop user user01;



















































