INSERT INTO plugs (ip, active, name) VALUES
    ('192.168.50.100', TRUE, '🚨 Goal!'),
    ('192.168.50.196', TRUE, '🛋️ Living Room Lamp 1'),
    ('192.168.50.190', TRUE, '🛋️ Living Room Lamp 2'),
    ('192.168.50.199', TRUE, '🛏️ Bedroom Lamp'),
    ('192.168.50.178', TRUE, '🎄 Tree Lights'),
    ('192.168.50.242', TRUE, '🎅 Gingerbread Man'),
    ('192.168.50.200', TRUE, '🎅 Front Lights')
ON CONFLICT (ip) DO NOTHING;
