-- EventosYa · tabla "eventos"
-- En Render pon VARIANTE = eventos
-- Cómo usarlo (Misión 1):
--   1. En Supabase abre "SQL Editor" (menú de la izquierda) y crea una consulta nueva (New query).
--   2. Pega TODO este archivo y presiona "Run".
--   3. Debe decir "Success. No rows returned". Revisa la tabla en "Table Editor".
-- Puedes correrlo otra vez: borra la tabla y la crea de nuevo con los datos de ejemplo.

drop table if exists eventos;

create table eventos (
  id          bigint generated always as identity primary key,  -- número único que pone la base de datos
  creado_en   timestamptz not null default now(),               -- cuándo se creó el registro
  cliente     text not null check (char_length(cliente) <= 120),
  telefono    text not null check (char_length(telefono) <= 120),
  fecha       date not null,
  hora        text not null,
  personas    int not null check (personas between 1 and 80),
  decoracion  text not null check (decoracion in ('Básico','Romántico','Corporativo','Temático')),
  platillo    text not null,
  nota        text
);

-- Regla del negocio: no puede haber dos eventos el mismo día a la misma hora.
-- Si alguien lo intenta, la base de datos lo rechaza y la API muestra un mensaje claro.
alter table eventos add constraint eventos_horario_unico unique (fecha, hora);

-- Seguridad: activamos RLS (Row Level Security) SIN políticas.
-- Resultado: nadie puede leer ni escribir esta tabla con las llaves públicas de Supabase.
-- Solo tu API entra, porque se conecta con el usuario dueño de la base de datos (DATABASE_URL).
alter table eventos enable row level security;

-- Datos de ejemplo para que la app no arranque vacía
insert into eventos (cliente, telefono, fecha, hora, personas, decoracion, platillo, nota) values
  ('Valentina Muñoz', '3001234567', current_date + 3, '19:00', 12, 'Temático', 'Bandeja paisa', 'Cumpleaños número 30, con torta propia'),
  ('Inversiones Andinas S.A.S.', '3109876543', current_date + 5, '12:00', 40, 'Corporativo', 'Lomo al trapo', 'Cierre de año del equipo de ventas'),
  ('Santiago Pérez', '3205551234', current_date + 7, '20:00', 2, 'Romántico', 'Pasta', null);
