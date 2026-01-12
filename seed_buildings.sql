BEGIN;

TRUNCATE TABLE
  ticket_labor_costs,
  attachments,
  messages,
  ticket_category_history,
  ticket_status_history,
  contractor_assignments,
  tickets,
  tenants,
  units,
  buildings,
  issue_categories,
  contractors,
  users,
  on_call_roster
RESTART IDENTITY CASCADE;

-- ==================================================
-- Buildings (IDs fixes)
-- ==================================================
INSERT INTO buildings (building_id, name, address, city, postal_code)
VALUES
  (1, 'Les Reinettes',    'Chemin des Vergers 43', 'Sion',     '1950'),
  (2, 'Residence Alpina', 'Avenue de la Gare 3',   'Martigny', '1920'),
  (3, 'Les Melezes',      'Route du Rawyl 12',     'Sierre',   '3960');

-- ==================================================
-- Units (IDs fixes) : 12 appartements
-- ==================================================
INSERT INTO units (unit_id, building_id, unit_number, floor)
VALUES
  (1,  1, 'A01', 0),
  (2,  1, 'A02', 0),
  (3,  1, 'A11', 1),
  (4,  1, 'A12', 1),
  (5,  2, 'B01', 0),
  (6,  2, 'B11', 1),
  (7,  2, 'B12', 1),
  (8,  2, 'B21', 2),
  (9,  3, 'C01', 0),
  (10, 3, 'C11', 1),
  (11, 3, 'C12', 1),
  (12, 3, 'C21', 2);

-- ==================================================
-- Issue categories (IDs fixes)
-- ==================================================
INSERT INTO issue_categories (category_id, name, sla_hours, description)
VALUES
  (1, 'Sanitaire',    24,  'fuites d''eau, wc, eviers'),
  (2, 'Chauffage',    2,   'radiateurs, chaudiere, thermostat'),
  (3, 'Electricite',  8,   'luminaire, prises, disjoncteurs'),
  (4, 'Peinture',     168, 'peinture ecaillage, trous, marques'),
  (5, 'General',      72,  'conciergerie, nettoyage, divers');

-- ==================================================
-- Tenants (IDs fixes + FK unit_id fixes)
-- ==================================================
INSERT INTO tenants (tenant_id, unit_id, first_name, last_name, email, phone, has_keys, access_notes)
VALUES
  (1,  1,  'Luca',   'Martin',   'luca.martin@netplus.ch',       '0792430201', TRUE,  'les cles sont sous le paillasson'),
  (2,  2,  'Sara',   'Bianchi',  'sara.bianchi@hotmail.com',     '0772334445', FALSE, 'Le concierge a les cles'),
  (3,  3,  'Emma',   'Dubois',   'emma.dubois@netplus.ch',       '0781234567', TRUE,  'les cles sont dans la boite aux lettres'),
  (4,  4,  'Noah',   'Besson',   'noah.besson@hes-so.ch',        '0781234679', TRUE,  'toujours disponible au 0781234679'),
  (5,  5,  'Jerome', 'Besson',   'jerome.besson@gmail.com',      '0781230079', TRUE,  'Disponible tous les jours apres 18:00'),
  (6,  6,  'Maya',   'Lovis',    'maya.lovis@outlook.com',       '0791112233', FALSE, 'Appeler avant de venir'),
  (7,  7,  'Enzo',   'Roux',     'enzo.roux@bluewin.ch',         '0782223344', TRUE,  'Boite a cles code 1234'),
  (8,  8,  'Ines',   'Favre',    'ines.favre@infomaniak.ch',     '0793334455', TRUE,  'Cles chez la voisine B11'),
  (9,  9,  'Tom',    'Perrin',   'tom.perrin@example.com',       '0774445566', FALSE, 'appartement toujours ouvert'),
  (10, 10, 'Alice',  'Moreau',   'alice.moreau@gmail.com',       '0791234567', TRUE,  'Cles sous le pot de fleurs'),
  (11, 11, 'Lucas',  'Bonvin',   'lucas.bonvin@netplus.ch',      '0782345678', TRUE,  'Disponible le matin uniquement'),
  (12, 12, 'Chloe',  'Rossier',  'chloe.rossier@hotmail.com',    '0793456789', FALSE, 'Contacter le proprietaire');

-- ==================================================
-- Contractors (IDs fixes - Zufferey fait 2 specialites)
-- ==================================================
INSERT INTO contractors (contractor_id, company_name, contact_name, email, phone, specialties)
VALUES
  (1, 'Vergeres SA',                  'Marc Vergeres',        'contact@plombpro.ch',   '0273220405', 'Sanitaire'),
  (2, 'Martin Froid',                 'Martin Perruchoud',    'service@mfroid.ch',     '0270000002', 'Chauffage'),
  (3, 'Oiken',                        'Nicolas Favre',        'info@oiken.ch',         '0270000003', 'Electricite'),
  (4, 'Devanthery Electricite Sarl',  'Thierry Devanthery',   't.devant@gmail.com',    '0784223450', 'Electricite'),
  (5, 'Zufferey Services Sarl',       'Olivier Zufferey',     'info@zuffserv.ch',      '0273221290', 'Peinture, General');

-- ==================================================
-- Users (IDs fixes)
-- ==================================================
INSERT INTO users (user_id, username, email, role)
VALUES
  (1, 'manager',   'manager@agence.ch',   'manager'),
  (2, 'admin',     'admin@agence.ch',     'admin'),
  (3, 'secretary', 'secretary@agence.ch', 'manager');

-- ==================================================
-- Tickets (avec scheduled_start, scheduled_end, access_windows)
-- ==================================================
INSERT INTO tickets
(ticket_id, unit_id, tenant_id, category_id, title, description, severity, status,
 assigned_contractor_id, assigned_at, 
 scheduled_start, scheduled_end, actual_start, actual_end,
 access_windows,
 created_at, updated_at, resolved_at, closed_at)
VALUES
  -- Ticket 1: Accepte, planifie demain matin
  (1, 1, 1, 1, 'Fuite sous evier cuisine', 
   'Fuite importante sous l''evier de la cuisine, eau qui coule en permanence.', 
   'moyen', 'Accepte', 
   1, NOW() - INTERVAL '5 hours',
   NOW() + INTERVAL '1 day 8 hours', NOW() + INTERVAL '1 day 10 hours', NULL, NULL,
   'Lundi-Vendredi: 08:00-12:00, 14:00-18:00',
   NOW() - INTERVAL '1 day', NOW() - INTERVAL '5 hours', NULL, NULL),
   
  -- Ticket 2: Planifie, intervention cet apres-midi
  (2, 2, 2, 2, 'Radiateur ne chauffe pas', 
   'Radiateur du salon completement froid malgre thermostat au maximum.', 
   'eleve', 'Planifie',
   2, NOW() - INTERVAL '8 hours',
   NOW() + INTERVAL '4 hours', NOW() + INTERVAL '6 hours', NULL, NULL,
   'Tous les jours: 09:00-20:00',
   NOW() - INTERVAL '2 days', NOW() - INTERVAL '8 hours', NULL, NULL),
   
  -- Ticket 3: Ouvert, urgent, pas encore assigne
  (3, 3, 3, 3, 'Prise electrique ne fonctionne plus', 
   'Prise murale du salon hors service, pas de courant.', 
   'eleve', 'Ouvert',
   NULL, NULL,
   NULL, NULL, NULL, NULL,
   'Lundi-Vendredi: 18:00-21:00, Samedi-Dimanche: 10:00-18:00',
   NOW() - INTERVAL '4 hours', NOW() - INTERVAL '4 hours', NULL, NULL),
   
  -- Ticket 4: Resolu et cloture, avec couts
  (4, 4, 4, 4, 'Peinture ecaillee fenetre', 
   'Peinture qui s''ecaille pres de la fenetre de la chambre.', 
   'faible', 'Resolu',
   5, NOW() - INTERVAL '8 days',
   NOW() - INTERVAL '7 days 9 hours', NOW() - INTERVAL '7 days 12 hours',
   NOW() - INTERVAL '7 days 9 hours', NOW() - INTERVAL '7 days 11 hours',
   'Lundi-Vendredi: 08:00-17:00',
   NOW() - INTERVAL '10 days', NOW() - INTERVAL '6 days', NOW() - INTERVAL '6 days', NOW() - INTERVAL '5 days'),
   
  -- Ticket 5: Accepte, planifie demain
  (5, 5, 5, 5, 'Porte entree immeuble coince', 
   'Porte d''entree de l''immeuble difficile a ouvrir, gonds rouilles.', 
   'moyen', 'Accepte',
   5, NOW() - INTERVAL '2 hours',
   NOW() + INTERVAL '1 day 14 hours', NOW() + INTERVAL '1 day 16 hours', NULL, NULL,
   'Tous les jours: 08:00-20:00',
   NOW() - INTERVAL '12 hours', NOW() - INTERVAL '2 hours', NULL, NULL),
   
  -- Ticket 6: Planifie aujourd'hui, avec couts prevus
  (6, 6, 6, 1, 'WC bouche', 
   'WC bouche, ecoulement tres lent, risque de debordement.', 
   'eleve', 'Planifie',
   1, NOW() - INTERVAL '1 day',
   NOW() + INTERVAL '2 hours', NOW() + INTERVAL '3 hours', NULL, NULL,
   'Mardi-Jeudi: 14:00-17:00',
   NOW() - INTERVAL '2 days', NOW() - INTERVAL '1 day', NULL, NULL),
   
  -- Ticket 7: Ouvert, critique, ouvert depuis plus de 48h (PAS de access_windows)
  (7, 7, 7, 2, 'Chauffage en panne', 
   'Chauffage completement en panne, appartement tres froid (5 degres).', 
   'critique', 'Ouvert',
   NULL, NULL,
   NULL, NULL, NULL, NULL,
   NULL,
   NOW() - INTERVAL '3 days', NOW() - INTERVAL '3 days', NULL, NULL),
   
  -- Ticket 8: Accepte, planifie la semaine prochaine
  (8, 8, 8, 3, 'Disjoncteur saute regulierement', 
   'Disjoncteur saute des qu''on utilise le four electrique.', 
   'eleve', 'Accepte',
   4, NOW() - INTERVAL '9 hours',
   NOW() + INTERVAL '3 days 10 hours', NOW() + INTERVAL '3 days 12 hours', NULL, NULL,
   'Lundi-Vendredi: 17:00-20:00, Weekend: 10:00-18:00',
   NOW() - INTERVAL '1 day', NOW() - INTERVAL '9 hours', NULL, NULL),
   
  -- Ticket 9: Ouvert, ouvert depuis plus de 48h
  (9, 9, 9, 5, 'Salissures hall entree', 
   'Salissures recurrentes dans le hall d''entree, besoin de nettoyage regulier.', 
   'faible', 'Ouvert',
   NULL, NULL,
   NULL, NULL, NULL, NULL,
   'Tous les jours: 08:00-18:00',
   NOW() - INTERVAL '4 days', NOW() - INTERVAL '4 days', NULL, NULL),
   
  -- Ticket 10: Resolu avec couts
  (10, 10, 10, 1, 'Robinet fuit', 
   'Robinet de la salle de bain fuit en permanence.', 
   'moyen', 'Resolu',
   1, NOW() - INTERVAL '5 days',
   NOW() - INTERVAL '4 days 9 hours', NOW() - INTERVAL '4 days 11 hours',
   NOW() - INTERVAL '4 days 9 hours', NOW() - INTERVAL '4 days 10 hours 30 minutes',
   'Lundi-Vendredi: 08:00-18:00',
   NOW() - INTERVAL '6 days', NOW() - INTERVAL '3 days', NOW() - INTERVAL '3 days', NULL),
   
  -- Ticket 11: Planifie avec horaires precis
  (11, 11, 11, 2, 'Thermostat defectueux', 
   'Thermostat du salon ne repond plus, impossible de regler la temperature.', 
   'moyen', 'Planifie',
   2, NOW() - INTERVAL '1 day',
   NOW() + INTERVAL '2 days 8 hours', NOW() + INTERVAL '2 days 10 hours', NULL, NULL,
   'Lundi-Vendredi: 08:00-12:00 uniquement',
   NOW() - INTERVAL '3 days', NOW() - INTERVAL '1 day', NULL, NULL),
   
  -- Ticket 12: Accepte, en attente planning
  (12, 12, 12, 4, 'Peinture abimee couloir', 
   'Peinture abimee dans le couloir suite a un demenagement.', 
   'faible', 'Accepte',
   5, NOW() - INTERVAL '6 hours',
   NULL, NULL, NULL, NULL,
   'Contacter proprietaire pour acces',
   NOW() - INTERVAL '2 days', NOW() - INTERVAL '6 hours', NULL, NULL),
   
  -- Ticket 13: Resolu rapidement avec couts
  (13, 1, 1, 3, 'Lumiere cage escalier grillee', 
   'Ampoule de la cage d''escalier grillee, remplacer par LED.', 
   'faible', 'Resolu',
   3, NOW() - INTERVAL '2 days',
   NOW() - INTERVAL '1 day 14 hours', NOW() - INTERVAL '1 day 15 hours',
   NOW() - INTERVAL '1 day 14 hours', NOW() - INTERVAL '1 day 14 hours 30 minutes',
   'Tous les jours: 08:00-20:00',
   NOW() - INTERVAL '3 days', NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day', NOW() - INTERVAL '12 hours'),
   
  -- Ticket 14: Planifie urgent
  (14, 5, 5, 1, 'Fuite chauffe-eau', 
   'Fuite importante du chauffe-eau, risque de degats des eaux.', 
   'critique', 'Planifie',
   1, NOW() - INTERVAL '3 hours',
   NOW() + INTERVAL '5 hours', NOW() + INTERVAL '7 hours', NULL, NULL,
   'Disponible apres 18:00 tous les jours',
   NOW() - INTERVAL '5 hours', NOW() - INTERVAL '3 hours', NULL, NULL),
   
  -- Ticket 15: Ouvert, attente depuis 48h+
  (15, 8, 8, 5, 'Boite aux lettres cassee', 
   'Serrure de la boite aux lettres cassee, impossible de recuperer le courrier.', 
   'moyen', 'Ouvert',
   NULL, NULL,
   NULL, NULL, NULL, NULL,
   'Lundi-Vendredi: 17:00-20:00',
   NOW() - INTERVAL '3 days 6 hours', NOW() - INTERVAL '3 days 6 hours', NULL, NULL);

-- ==================================================
-- Status history
-- ==================================================
INSERT INTO ticket_status_history
(history_id, ticket_id, old_status, new_status, changed_by_user_id, changed_by_role, reason, created_at)
VALUES
  (1,  1,  NULL, 'Ouvert',    NULL, 'tenant',  'Creation du ticket',          NOW() - INTERVAL '1 day'),
  (2,  1,  'Ouvert', 'Accepte', 1,  'manager', 'Ticket pris en charge',       NOW() - INTERVAL '5 hours'),
  (3,  2,  NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '2 days'),
  (4,  2,  'Ouvert', 'Accepte', 1,  'manager', 'Assignation prestataire',     NOW() - INTERVAL '8 hours'),
  (5,  2,  'Accepte', 'Planifie', 1, 'manager', 'Intervention programmee',    NOW() - INTERVAL '8 hours'),
  (6,  3,  NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '4 hours'),
  (7,  4,  NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '10 days'),
  (8,  4,  'Ouvert', 'Accepte', 1,  'manager', 'Assignation peintre',         NOW() - INTERVAL '8 days'),
  (9,  4,  'Accepte', 'Planifie', 1, 'manager', 'Rendez-vous fixe',           NOW() - INTERVAL '8 days'),
  (10, 4,  'Planifie', 'Resolu', 1, 'manager', 'Travaux termines',            NOW() - INTERVAL '6 days'),
  (11, 5,  NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '12 hours'),
  (12, 5,  'Ouvert', 'Accepte', 1,  'manager', 'Pris en charge',              NOW() - INTERVAL '2 hours'),
  (13, 6,  NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '2 days'),
  (14, 6,  'Ouvert', 'Accepte', 1,  'manager', 'Plombier assigne',            NOW() - INTERVAL '1 day'),
  (15, 6,  'Accepte', 'Planifie', 1, 'manager', 'Intervention ce jour',       NOW() - INTERVAL '1 day'),
  (16, 7,  NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket URGENT', NOW() - INTERVAL '3 days'),
  (17, 8,  NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '1 day'),
  (18, 8,  'Ouvert', 'Accepte', 1,  'manager', 'Electricien contacte',        NOW() - INTERVAL '9 hours'),
  (19, 9,  NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '4 days'),
  (20, 10, NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '6 days'),
  (21, 10, 'Ouvert', 'Accepte', 1,  'manager', 'Plombier assigne',            NOW() - INTERVAL '5 days'),
  (22, 10, 'Accepte', 'Planifie', 1, 'manager', 'RDV planifie',               NOW() - INTERVAL '5 days'),
  (23, 10, 'Planifie', 'Resolu', 1, 'manager', 'Reparation effectuee',        NOW() - INTERVAL '3 days'),
  (24, 11, NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '3 days'),
  (25, 11, 'Ouvert', 'Accepte', 1,  'manager', 'Chauffagiste contacte',       NOW() - INTERVAL '1 day'),
  (26, 11, 'Accepte', 'Planifie', 1, 'manager', 'Intervention planifiee',     NOW() - INTERVAL '1 day'),
  (27, 12, NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '2 days'),
  (28, 12, 'Ouvert', 'Accepte', 1,  'manager', 'En attente disponibilites',   NOW() - INTERVAL '6 hours'),
  (29, 13, NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '3 days'),
  (30, 13, 'Ouvert', 'Accepte', 1,  'manager', 'Electricien assigne',         NOW() - INTERVAL '2 days'),
  (31, 13, 'Accepte', 'Planifie', 1, 'manager', 'Intervention programmee',    NOW() - INTERVAL '2 days'),
  (32, 13, 'Planifie', 'Resolu', 1, 'manager', 'Ampoule remplacee',           NOW() - INTERVAL '1 day'),
  (33, 14, NULL, 'Ouvert',      NULL, 'tenant',  'Creation ticket URGENT',    NOW() - INTERVAL '5 hours'),
  (34, 14, 'Ouvert', 'Accepte', 1,  'manager', 'URGENT - Plombier en route',  NOW() - INTERVAL '3 hours'),
  (35, 14, 'Accepte', 'Planifie', 1, 'manager', 'Intervention ce soir',       NOW() - INTERVAL '3 hours'),
  (36, 15, NULL, 'Ouvert',      NULL, 'tenant',  'Creation du ticket',        NOW() - INTERVAL '3 days 6 hours');

-- ==================================================
-- Contractor assignments
-- ==================================================
INSERT INTO contractor_assignments (assignment_id, ticket_id, contractor_id, status, created_at)
VALUES
  (1,  1,  1, 'assigned',  NOW() - INTERVAL '5 hours'),
  (2,  2,  2, 'assigned',  NOW() - INTERVAL '8 hours'),
  (3,  4,  5, 'completed', NOW() - INTERVAL '8 days'),
  (4,  5,  5, 'assigned',  NOW() - INTERVAL '2 hours'),
  (5,  6,  1, 'assigned',  NOW() - INTERVAL '1 day'),
  (6,  8,  4, 'assigned',  NOW() - INTERVAL '9 hours'),
  (7,  10, 1, 'completed', NOW() - INTERVAL '5 days'),
  (8,  11, 2, 'assigned',  NOW() - INTERVAL '1 day'),
  (9,  12, 5, 'assigned',  NOW() - INTERVAL '6 hours'),
  (10, 13, 3, 'completed', NOW() - INTERVAL '2 days'),
  (11, 14, 1, 'assigned',  NOW() - INTERVAL '3 hours');

-- ==================================================
-- Labor costs (couts main d'oeuvre)
-- ==================================================
INSERT INTO ticket_labor_costs (labor_id, ticket_id, contractor_id, hours_worked, hourly_rate, total_cost, description, created_at)
VALUES
  (1, 4,  5, 2.00,  120.00, 240.00,  'Preparation + retouches peinture fenetre',       NOW() - INTERVAL '6 days'),
  (2, 10, 1, 1.50,  95.00,  142.50,  'Remplacement joint robinet salle de bain',       NOW() - INTERVAL '3 days'),
  (3, 13, 3, 0.50,  85.00,  42.50,   'Remplacement ampoule LED cage escalier',         NOW() - INTERVAL '1 day'),
  (4, 6,  1, 0.00,  95.00,  0.00,    'Intervention prevue - debouchage WC',            NOW() - INTERVAL '1 day'),
  (5, 4,  5, 1.00,  120.00, 120.00,  'Materiaux peinture (pot 2.5L + rouleau)',        NOW() - INTERVAL '6 days'),
  (6, 10, 1, 0.00,  0.00,   35.00,   'Joint + visserie',                               NOW() - INTERVAL '3 days'),
  (7, 13, 3, 0.00,  0.00,   12.00,   'Ampoule LED 15W',                                NOW() - INTERVAL '1 day');

COMMIT;