-- demo people and requests

-- every demo account signs in with the password "demo" (shown on /signin)
with pw as (select crypt('demo', genSalt('bf', 12)) as hash)
insert into users (email, name, passwordHash, role)
     select v.email, v.name, pw.hash, 'manager'
       from pw, (values
         ('maya@example.com',   'Maya Okafor'),
         ('daniel@example.com', 'Daniel Reyes')
       ) v(email, name);

insert into users (email, name, passwordHash, role, managerId)
     select v.email, v.name, m.passwordHash, 'employee', m.id
       from (values
         ('priya@example.com',  'Priya Shah',     'maya@example.com'),
         ('sam@example.com',    'Sam Whitfield',  'maya@example.com'),
         ('lena@example.com',   'Lena Novak',     'maya@example.com'),
         ('omar@example.com',   'Omar Haddad',    'maya@example.com'),
         ('jules@example.com',  'Jules Moreau',   'maya@example.com'),
         ('aiko@example.com',   'Aiko Tanaka',    'daniel@example.com'),
         ('marcus@example.com', 'Marcus Bell',    'daniel@example.com'),
         ('noor@example.com',   'Noor Rahman',    'daniel@example.com'),
         ('theo@example.com',   'Theo Lindqvist', 'daniel@example.com'),
         ('rosa@example.com',   'Rosa Jimenez',   'daniel@example.com')
       ) v(email, name, managerEmail)
       join users m on m.email = v.managerEmail;

insert into balances (userId, type, allowanceDays)
     select u.id, t.type::timeOffType, t.days + case when t.type = 'vacation' and u.name < 'M' then 5 else 0 end
       from users u
 cross join (values ('vacation', 15), ('sick', 10), ('personal', 3)) t(type, days)
      where u.role = 'employee';

-- mon 0 is this month, 1 is next; day is the day of that month, moved off a
-- weekend so every request costs at least one working day
insert into requests (userId, managerId, type, startDate, endDate, days, note, status, decisionComment, createdAt, decidedAt)
     select u.id,
            u.managerId,
            v.type::timeOffType,
            s.d,
            s.d + v.len - 1,
            workingDays(s.d, s.d + v.len - 1),
            v.note,
            v.status::requestStatus,
            v.comment,
            least(now() - interval '1 hour', s.d - interval '12 days'),
            case when v.status in ('approved', 'denied')
                 then least(now() - interval '30 minutes', s.d - interval '10 days')
            end
       from (values
         ('priya@example.com',  'vacation', 0,  8, 4, 'approved',  'Lake cabin with family',        ''),
         ('priya@example.com',  'personal', 1, 20, 1, 'pending',   'Moving apartments',             ''),
         ('sam@example.com',    'sick',     0, 15, 2, 'approved',  'Flu',                           'Feel better.'),
         ('sam@example.com',    'personal', 0, 30, 1, 'pending',   'Afternoon appointment',         ''),
         ('sam@example.com',    'vacation', 1, 12, 5, 'pending',   'Visiting my sister in Lisbon',  ''),
         ('lena@example.com',   'vacation', 0, 22, 3, 'denied',    'Long weekend',                  'Launch week. Can we look at early October instead?'),
         ('lena@example.com',   'vacation', 1,  5, 3, 'approved',  'Long weekend, rescheduled',     'Enjoy it.'),
         ('omar@example.com',   'personal', 0, 29, 1, 'cancelled', 'Car inspection',                ''),
         ('omar@example.com',   'vacation', 1, 19, 5, 'approved',  'Hiking in the Dolomites',       ''),
         ('jules@example.com',  'sick',     1,  1, 1, 'approved',  'Dental surgery',                ''),
         ('jules@example.com',  'vacation', 1, 26, 4, 'pending',   'Conference, then a few days',   ''),
         ('aiko@example.com',   'vacation', 0,  1, 4, 'approved',  'Stretching the long weekend',   ''),
         ('aiko@example.com',   'personal', 1,  9, 1, 'pending',   'School event',                  ''),
         ('marcus@example.com', 'sick',     0, 24, 1, 'approved',  'Migraine',                      ''),
         ('marcus@example.com', 'vacation', 1, 12, 5, 'approved',  'Wedding in Oaxaca',             'Congratulations!'),
         ('noor@example.com',   'vacation', 0, 14, 5, 'approved',  'Family visit',                  ''),
         ('noor@example.com',   'vacation', 1, 21, 3, 'denied',    'Short trip',                    'Rosa has asked for that week already. Could you shift it by one?'),
         ('theo@example.com',   'personal', 1,  2, 1, 'cancelled', 'Plans changed',                 ''),
         ('theo@example.com',   'vacation', 1, 15, 2, 'pending',   'Long weekend',                  ''),
         ('rosa@example.com',   'sick',     0, 10, 1, 'approved',  'Doctor''s appointment',         ''),
         ('rosa@example.com',   'vacation', 1, 22, 5, 'pending',   'Road trip up the coast',        '')
       ) v(email, type, mon, day, len, status, note, comment)
       join users u on u.email = v.email
 cross join lateral (
       select b.d + case extract(isodow from b.d) when 6 then 2 when 7 then 1 else 0 end as d
         from (select (date_trunc('month', current_date) + make_interval(months => v.mon))::date + v.day - 1 as d) b
     ) s;
