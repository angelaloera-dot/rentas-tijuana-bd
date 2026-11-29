// Consultas sobre la base de datos tijuana_rentals ya migrada a MongoDB.
// Cada consulta equivale a una de Consultas.sql (se indica cuál). Las relaciones se resuelven con $lookup.
// Primero hay que migrar desde la app (modo referencias y, para la última consulta, modo embebido).
// Ejecutar con:  portable\mongosh\bin\mongosh.exe --port 27019 --file MongoDB\Consultas.js

db = db.getSiblingDB("tijuana_rentals");

function mostrar(titulo, filas) {
  print("\n===== " + titulo + " =====");
  filas.forEach(function (fila) { printjson(fila); });
  print("(" + filas.length + " resultados)");
}

// Ids de las operaciones, para no repetir el $lookup en cada consulta
var renta = db.operation_types.findOne({ operation_name: "renta" }).operation_type_id;
var venta = db.operation_types.findOne({ operation_name: "venta" }).operation_type_id;

// Q01. Cuántos documentos tiene cada colección (equivale a contar los registros de cada tabla).
var q01 = db.getCollectionNames().sort().map(function (nombre) {
  return { coleccion: nombre, documentos: db.getCollection(nombre).countDocuments({}) };
});
mostrar("Q01. Documentos por colección", q01);

// Q02. Renta promedio, mínima y máxima por zona (Consultas.sql Q02).
var q02 = db.listings.aggregate([
  { $match: { operation_type_id: renta } },
  { $lookup: { from: "neighborhoods", localField: "neighborhood_id", foreignField: "neighborhood_id", as: "n" } },
  { $unwind: { path: "$n", preserveNullAndEmptyArrays: true } },
  { $lookup: { from: "zones", localField: "n.zone_id", foreignField: "zone_id", as: "z" } },
  { $unwind: { path: "$z", preserveNullAndEmptyArrays: true } },
  { $group: {
      _id: { $ifNull: ["$z.zone_name", "Sin ubicar"] },
      anuncios: { $sum: 1 },
      renta_promedio: { $avg: "$price" },
      renta_minima: { $min: "$price" },
      renta_maxima: { $max: "$price" }
  } },
  { $project: { _id: 0, zona: "$_id", anuncios: 1, renta_promedio: { $round: ["$renta_promedio", 2] }, renta_minima: 1, renta_maxima: 1 } },
  { $sort: { renta_promedio: -1 } }
]).toArray();
mostrar("Q02. Renta por zona", q02);

// Q03. Las 10 colonias con la renta promedio más alta, con 3 anuncios o más (Consultas.sql Q04).
var q03 = db.listings.aggregate([
  { $match: { operation_type_id: renta, neighborhood_id: { $exists: true } } },
  { $group: { _id: "$neighborhood_id", anuncios: { $sum: 1 }, renta_promedio: { $avg: "$price" } } },
  { $match: { anuncios: { $gte: 3 } } },
  { $lookup: { from: "neighborhoods", localField: "_id", foreignField: "neighborhood_id", as: "n" } },
  { $unwind: "$n" },
  { $project: { _id: 0, colonia: "$n.neighborhood_name", anuncios: 1, renta_promedio: { $round: ["$renta_promedio", 2] } } },
  { $sort: { renta_promedio: -1 } },
  { $limit: 10 }
]).toArray();
mostrar("Q03. Colonias más caras", q03);

// Q04. Cuántos salarios mínimos mensuales de la ZLFN (30.4 días) cuesta la renta promedio de cada zona (Consultas.sql Q06).
var zlfn = db.wage_zones.findOne({ zone_code: "zlfn" }).wage_zone_id;
var salario = db.minimum_wages.findOne({ wage_zone_id: zlfn, wage_year: 2026 }).daily_amount * 30.4;
var q04 = q02.map(function (fila) {
  return { zona: fila.zona, renta_promedio: fila.renta_promedio, salarios_minimos: Math.round(fila.renta_promedio / salario * 100) / 100 };
});
mostrar("Q04. Salarios mínimos por zona (salario mensual ZLFN 2026 = " + salario.toFixed(2) + ")", q04);

// Q05. Porcentaje de rentas que mencionan un precio en dólares (Consultas.sql Q08).
var q05 = db.listings.aggregate([
  { $match: { operation_type_id: renta } },
  { $group: { _id: null, anuncios: { $sum: 1 }, mencionan_dolares: { $sum: "$mentions_usd" } } },
  { $project: { _id: 0, anuncios: 1, mencionan_dolares: 1,
                porcentaje: { $round: [{ $multiply: [{ $divide: ["$mencionan_dolares", "$anuncios"] }, 100] }, 2] } } }
]).toArray();
mostrar("Q05. Rentas que mencionan dólares", q05);

// Q06. Amenidades más anunciadas en rentas (Consultas.sql Q11).
var q06 = db.listing_amenities.aggregate([
  { $lookup: { from: "listings", localField: "listing_id", foreignField: "listing_id", as: "l" } },
  { $unwind: "$l" },
  { $match: { "l.operation_type_id": renta } },
  { $group: { _id: "$amenity_id", anuncios: { $sum: 1 } } },
  { $lookup: { from: "amenities", localField: "_id", foreignField: "amenity_id", as: "a" } },
  { $unwind: "$a" },
  { $lookup: { from: "amenity_categories", localField: "a.amenity_category_id", foreignField: "amenity_category_id", as: "c" } },
  { $unwind: "$c" },
  { $project: { _id: 0, amenidad: "$a.amenity_name", categoria: "$c.category_name", anuncios: 1 } },
  { $sort: { anuncios: -1 } },
  { $limit: 15 }
]).toArray();
mostrar("Q06. Amenidades más anunciadas", q06);

// Q07. Los 5 anunciantes con más anuncios por operación (Consultas.sql Q15).
var q07 = db.listings.aggregate([
  { $match: { advertiser_id: { $exists: true } } },
  { $group: { _id: { operacion: "$operation_type_id", anunciante: "$advertiser_id" }, anuncios: { $sum: 1 } } },
  { $lookup: { from: "advertisers", localField: "_id.anunciante", foreignField: "advertiser_id", as: "a" } },
  { $unwind: "$a" },
  { $setWindowFields: { partitionBy: "$_id.operacion", sortBy: { anuncios: -1 }, output: { lugar: { $denseRank: {} } } } },
  { $match: { lugar: { $lte: 5 } } },
  { $project: { _id: 0, operacion: { $cond: [{ $eq: ["$_id.operacion", renta] }, "renta", "venta"] },
                anunciante: "$a.advertiser_name", anuncios: 1, lugar: 1 } },
  { $sort: { operacion: 1, lugar: 1 } }
]).toArray();
mostrar("Q07. Anunciantes con más anuncios", q07);

// Q08. Años de renta que equivalen al precio de compra por zona (Consultas.sql Q10).
var precios = db.listings.aggregate([
  { $lookup: { from: "neighborhoods", localField: "neighborhood_id", foreignField: "neighborhood_id", as: "n" } },
  { $unwind: "$n" },
  { $lookup: { from: "zones", localField: "n.zone_id", foreignField: "zone_id", as: "z" } },
  { $unwind: "$z" },
  { $group: { _id: { zona: "$z.zone_name", operacion: "$operation_type_id" }, promedio: { $avg: "$price" } } }
]).toArray();
var q08 = [];
precios.forEach(function (v) {
  if (v._id.operacion !== venta) return;
  var r = precios.find(function (x) { return x._id.zona === v._id.zona && x._id.operacion === renta; });
  if (r) q08.push({ zona: v._id.zona, anos_de_renta: Math.round(v.promedio / (r.promedio * 12) * 10) / 10 });
});
q08.sort(function (a, b) { return b.anos_de_renta - a.anos_de_renta; });
mostrar("Q08. Años de renta para comprar", q08);

// Q09. Dato incompleto: anuncios que no tienen superficie, recámaras o colonia.
// En MySQL esos valores son NULL; en MongoDB el campo simplemente no existe en el documento.
var q09 = [
  { campo: "area_m2", documentos_sin_campo: db.listings.countDocuments({ area_m2: { $exists: false } }) },
  { campo: "bedrooms", documentos_sin_campo: db.listings.countDocuments({ bedrooms: { $exists: false } }) },
  { campo: "neighborhood_id", documentos_sin_campo: db.listings.countDocuments({ neighborhood_id: { $exists: false } }) },
  { campo: "is_furnished", documentos_sin_campo: db.listings.countDocuments({ is_furnished: { $exists: false } }) }
];
mostrar("Q09. Documentos sin cada campo", q09);

// Q10. Modo embebido: la misma renta por tipo de inmueble, pero sin $lookup porque el tipo de inmueble
// y la operación vienen dentro de cada documento.
var embebido = db.getSiblingDB("tijuana_rentals_embebido");
if (embebido.listings.countDocuments({}) > 0) {
  var q10 = embebido.listings.aggregate([
    { $match: { "operation_type.operation_name": "renta" } },
    { $group: { _id: "$property_type.type_name", anuncios: { $sum: 1 }, renta_promedio: { $avg: "$price" } } },
    { $project: { _id: 0, tipo: "$_id", anuncios: 1, renta_promedio: { $round: ["$renta_promedio", 2] } } },
    { $sort: { renta_promedio: -1 } }
  ]).toArray();
  mostrar("Q10. Renta por tipo de inmueble (modo embebido)", q10);
} else {
  print("\nQ10. Para esta consulta migra también en modo embebido (base tijuana_rentals_embebido).");
}
