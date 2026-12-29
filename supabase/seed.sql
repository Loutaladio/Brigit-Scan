-- Données initiales Brigi+ Scan
insert into public.announcements(title, name, message, month, day, enabled, max_particles, sound)
values ('Joyeux anniversaire !', 'Monsieur Gaëtan MVIBUNDULU', 'Toute l’équipe Brigi+ Scan vous souhaite une merveilleuse journée.', 12, 30, true, 150, false);

insert into public.drones(name, label, description, endurance_min, speed_kmh, camera_mp, rotors) values
('Sparrow S4', 'Light', 'Agile et précis pour les petites parcelles.', 28, 42, 24, 4),
('Kestrel H6', 'Balanced', 'Six rotors and a multispectral eye', 38, 64, 48, 6),
('Condor X8', 'Big farms', 'Maps whole farms in one go', 45, 50, 61, 8);

insert into public.farms(name, config) values (
  'Brigi Demo Farm',
  '{"fields":[{"name":"North Wheat","type":"Wheat"},{"name":"East Corn","type":"Corn"}],"anomalies":[{"type":"pest","field_name":"North Wheat"},{"type":"unhealthy","field_name":"North Wheat"},{"type":"other","field_name":"North Wheat"}]}'::jsonb
);
