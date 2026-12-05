// EventosYa · reservas de eventos especiales para un restaurante
// Problema: el restaurante agenda cumpleaños, cenas y eventos corporativos por WhatsApp
// y se le cruzan los horarios, la decoración y el menú.
// Reglas del negocio:
//   - No puede haber dos eventos el mismo día a la misma hora (lo garantiza db/eventos.sql).
//   - Entre 1 y 80 personas por evento (lo revisan validar.js y la base de datos).

module.exports = {
  id: "eventos",
  nombre: "EventosYa",
  eslogan: "Reserva tu evento: fecha, decoración y menú en un solo lugar",
  icono: "🍽️",
  color: "#b45309",
  tabla: "eventos",
  titulo: "Nuevo evento",
  tituloLista: "Próximos eventos",
  boton: "Reservar evento",
  campos: [
    { nombre: "cliente", etiqueta: "Nombre del cliente", tipo: "texto", requerido: true },
    { nombre: "telefono", etiqueta: "Teléfono o WhatsApp", tipo: "texto", requerido: true },
    { nombre: "fecha", etiqueta: "Fecha del evento", tipo: "fecha", requerido: true },
    { nombre: "hora", etiqueta: "Hora", tipo: "opcion", requerido: true, opciones: ["12:00", "13:00", "18:00", "19:00", "20:00"] },
    { nombre: "personas", etiqueta: "Número de personas", tipo: "numero", requerido: true, minimo: 1, maximo: 80 },
    { nombre: "decoracion", etiqueta: "Plan de decoración", tipo: "opcion", requerido: true, opciones: ["Básico", "Romántico", "Corporativo", "Temático"] },
    { nombre: "platillo", etiqueta: "Platillo", tipo: "opcion", requerido: true, opciones: ["Bandeja paisa", "Lomo al trapo", "Pasta", "Menú vegetariano"] },
    { nombre: "nota", etiqueta: "Nota para el restaurante", tipo: "parrafo", requerido: false },
  ],
  // Si la base de datos rechaza un duplicado (ver db/eventos.sql), la API responde este mensaje
  mensajeDuplicado: "Ya hay un evento ese día a esa hora. Elige otro horario.",
};
