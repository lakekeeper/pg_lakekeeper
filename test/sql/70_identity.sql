-- Users, roles and the edges between them.

SELECT pgl_test.inlined('SELECT * FROM pglakekeeper.users');
SELECT pgl_test.inlined('SELECT * FROM pglakekeeper.role');
SELECT pgl_test.inlined('SELECT * FROM pglakekeeper.role_assignment');
SELECT pgl_test.inlined('SELECT * FROM pglakekeeper.role_membership');

SELECT user_id, name, email, user_type, last_updated_with
FROM pglakekeeper.users
ORDER BY user_id;

SELECT name, description, provider_id, source_id = ident_source AS ident_matches
FROM pglakekeeper.role, LATERAL (SELECT split_part(ident, '~', 2)) AS s(ident_source)
ORDER BY name;

SELECT pgl_test.ok(
    (SELECT count(*) FROM pglakekeeper.users u
     JOIN pglakekeeper.role_assignment a ON a.user_id = u.user_id
     JOIN pglakekeeper.role r USING (role_id)
     WHERE u.user_id = 'oidc~alice' AND r.name = 'analysts') = 1,
    'a user is a member of the role it was added to');

SELECT parent.name AS parent_role, member.name AS member_role
FROM pglakekeeper.role_membership m
JOIN pglakekeeper.role parent ON parent.role_id = m.parent_role_id
JOIN pglakekeeper.role member ON member.role_id = m.member_role_id
ORDER BY parent.name, member.name;

SELECT pgl_test.ok(
    (SELECT array_agg(u.user_id ORDER BY u.user_id) FROM pglakekeeper.users u)
        = (SELECT array_agg(x->>'id' ORDER BY x->>'id')
           FROM pgl_test.api a, jsonb_array_elements(a.body->'users') x
           WHERE a.name = 'user_list'),
    'the users view matches the user list endpoint');

SELECT pgl_test.ok(
    (SELECT array_agg(r.name ORDER BY r.name) FROM pglakekeeper.role r)
        = (SELECT array_agg(x->>'name' ORDER BY x->>'name')
           FROM pgl_test.api a, jsonb_array_elements(a.body->'roles') x
           WHERE a.name = 'role_list'),
    'the role view matches the role list endpoint');
