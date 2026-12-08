import '../../../l10n/catalog/catalog.dart';
import 'legal_info.dart';

class LegalSection {
  final String title;
  final String body;
  const LegalSection(this.title, this.body);
}

/// A legal text. The app shows it and the web copy is written from it, so both
/// always say the same.
class LegalDocument {
  final String title;
  final List<LegalSection> sections;
  const LegalDocument(this.title, this.sections);

  String toMarkdown() {
    final blocks = [
      '# $title — ${LegalInfo.appName}',
      LegalInfo.effectiveText,
      for (final section in sections) '## ${section.title}\n\n${section.body}',
    ];
    return '${blocks.join('\n\n')}\n';
  }
}


Map<String, Object?> get _blanks => {
      'appName': LegalInfo.appName,
      'responsible': LegalInfo.responsible,
      'contact': LegalInfo.contact,
      'country': tr(LegalInfo.country),
      'minAge': LegalInfo.minimumAge,
    };

/// One section, written in Spanish with `{blanks}` and translated when read.
LegalSection _s(String title, String body) => LegalSection(tr(title), trf(body, _blanks));

// Every statement here describes what the app does today. Change the app (ads,
// accounts, analytics, purchases) and this text must change first.

LegalDocument get privacyPolicy => LegalDocument(tr('Política de privacidad'), [
  _s(
    'Responsable',
    '{responsible}, desde {country}, es responsable del juego {appName}. '
        'Contacto: {contact}.',
  ),
  _s(
    'Resumen',
    'No necesitas cuenta. No pedimos tu nombre, correo, teléfono, ubicación, contactos, fotos, cámara ni '
        'micrófono. Hoy el juego no tiene anuncios, analítica ni compras con dinero real, y no vendemos datos.',
  ),
  _s(
    'Qué se guarda en tu dispositivo',
    'Tu partida: progreso, niveles, estadísticas, logros, racha, monedas virtuales, objetos obtenidos, '
        'ajustes (como el idioma) y la fecha en que abriste el juego por primera vez. Se usa solo para que el juego funcione '
        'y no se nos envía.',
  ),
  _s(
    'Conexiones a internet',
    'Para que la ruleta y los premios diarios no dependan del reloj del teléfono, el juego pide la hora a '
        'un servidor de Google (time.google.com). Como en cualquier conexión, ese servidor recibe tu '
        'dirección IP. No le enviamos datos de tu partida. El tratamiento que haga Google se rige por su '
        'propia política de privacidad.',
  ),
  _s(
    'Copia de seguridad de Android',
    'Si tienes activada la copia de seguridad de tu dispositivo, Android puede guardar los datos del juego '
        'en tu cuenta de Google y restaurarlos al reinstalar. Puedes desactivarla en los ajustes del '
        'teléfono.',
  ),
  _s(
    'Permisos',
    'Internet y estado de la red (hora y aviso de conexión), vibración (respuesta al jugar), mantener el '
        'dispositivo despierto (reproducción dentro del juego) y notificaciones (solo si las activas) con '
        'el aviso de reinicio, para volver a programarlas al reiniciar el teléfono.',
  ),
  _s(
    'Notificaciones',
    'Si lo aceptas, el juego te recuerda que tu giro gratis está listo, que hay un desafío diario nuevo o '
        'que tu racha está en riesgo, con un máximo de dos al día. Los avisos se programan en tu dispositivo '
        'a partir de tu actividad en el juego: no pasan por ningún servidor ni se comparten. Android te '
        'pide permiso, y puedes apagarlos en Ajustes del juego o del teléfono cuando quieras.',
  ),
  _s(
    'Conservación y borrado',
    'Los datos permanecen en tu dispositivo hasta que los borres. Puedes reiniciar estadísticas desde '
        'Ajustes. Para borrar todo, usa los ajustes de Android (Aplicaciones, {appName}, '
        'Almacenamiento, Borrar datos) o desinstala el juego. Una copia de seguridad de Android, si existe, '
        'se administra desde tu cuenta de Google.',
  ),
  _s(
    'Seguridad',
    'Los datos se guardan en el almacenamiento privado de la aplicación que ofrece Android. Ningún sistema '
        'es infalible: protege el acceso a tu dispositivo.',
  ),
  _s(
    'Edad',
    'El juego está dirigido a personas de {minAge} años o más. No recopilamos a sabiendas '
        'datos personales de niños, niñas ni adolescentes.',
  ),
  _s(
    'Tus derechos',
    'La Ley 1581 de 2012 te permite conocer, actualizar y rectificar tus datos, pedir prueba de tu '
        'autorización, saber cómo se usan, acceder a ellos gratis, revocar la autorización o pedir su '
        'supresión en los casos que la ley señala, y presentar quejas ante la Superintendencia de Industria '
        'y Comercio. Escríbenos a {contact}: las consultas se atienden en máximo 10 días hábiles '
        'y los reclamos en máximo 15 días hábiles, con las prórrogas que permite la ley.',
  ),
  _s(
    'Derechos según tu país',
    'Si vives fuera de Colombia, también te amparan las normas de tu país. Por ejemplo: en Brasil, la Ley '
        'General de Protección de Datos (LGPD, Ley 13.709 de 2018); en la Unión Europea, el Espacio '
        'Económico Europeo y el Reino Unido, el Reglamento General de Protección de Datos (RGPD), que incluye '
        'acceso, rectificación, supresión, oposición y portabilidad, y el derecho a reclamar ante tu '
        'autoridad de control; en México, la Ley Federal de Protección de Datos Personales en Posesión de los '
        'Particulares; en Argentina, la Ley 25.326; en Chile, la Ley 19.628 y sus reformas; en Perú, la Ley '
        '29733; y en Estados Unidos, la ley COPPA (el juego no está dirigido a menores de 13 años) y las '
        'leyes de privacidad de cada estado. Como los datos del juego no llegan a nuestros servidores, casi '
        'todos estos derechos los ejerces directamente en tu dispositivo; para lo demás, escríbenos a '
        '{contact}.',
  ),
  _s(
    'Cambios',
    'Si el juego empieza a tratar datos de otra forma (por ejemplo, con anuncios), actualizaremos esta '
        'política antes y, cuando corresponda, pediremos tu consentimiento.',
  ),
]);

LegalDocument get termsOfUse => LegalDocument(tr('Términos de uso'), [
  _s(
    'Aceptación',
    'Al jugar {appName} aceptas estos términos y la Política de privacidad. Si no estás de '
        'acuerdo, no uses el juego. Responsable: {responsible}.',
  ),
  _s(
    'Edad',
    'Necesitas tener {minAge} años o más. Si eres menor de edad, úsalo con permiso de tu '
        'madre, padre o representante.',
  ),
  _s(
    'Licencia',
    'Te damos permiso personal, no exclusivo e intransferible para jugar sin fines comerciales. No puedes '
        'copiar, vender ni redistribuir el juego o sus contenidos, ni manipularlo para obtener ventajas, '
        'salvo lo que la ley permita.',
  ),
  _s(
    'Monedas y objetos virtuales',
    'Las gemas, fichas, consumibles y objetos de colección no tienen valor en dinero: no se pueden '
        'canjear, vender ni transferir fuera del juego. Se guardan en tu dispositivo y pueden perderse si '
        'borras los datos o desinstalas. Hoy no se venden por dinero real. Podemos ajustar precios, premios '
        'y contenidos para mantener el equilibrio del juego.',
  ),
  _s(
    'Premios al azar',
    'La ruleta y algunos cofres entregan premios al azar. No se compran con dinero real. Las '
        'probabilidades están en Ajustes, apartado Probabilidades.',
  ),
  _s(
    'Propiedad intelectual',
    'El juego y sus contenidos pertenecen al responsable o se usan con licencia. Las bibliotecas y fuentes '
        'de terceros conservan sus propias licencias, disponibles en Ajustes, apartado Licencias.',
  ),
  _s(
    'Disponibilidad y responsabilidad',
    'Trabajamos para que el juego funcione bien, pero no garantizamos que nunca falle o que tu progreso no '
        'se pierda. En la medida en que la ley lo permita, no respondemos por daños indirectos. Nada de esto '
        'limita los derechos que te reconoce la Ley 1480 de 2011 (Estatuto del Consumidor) ni otras normas '
        'de protección al consumidor que te apliquen.',
  ),
  _s(
    'Consumidores de otros países',
    'Si vives en otro país, nada de estos términos limita los derechos de consumo que tu ley local te '
        'reconoce y que no pueden renunciarse, como el Código de Defensa del Consumidor de Brasil o las normas '
        'de consumo de la Unión Europea.',
  ),
  _s(
    'Cambios y ley aplicable',
    'Podemos actualizar estos términos; la fecha de vigencia indica la última versión. Se rigen por las '
        'leyes de {country}.',
  ),
  _s('Contacto', '{contact}'),
]);

LegalDocument get purchasesPolicy => LegalDocument(tr('Compras y reembolsos'), [
  _s(
    'Estado actual',
    'Hoy no se vende nada por dinero real: las gemas, fichas y objetos se ganan jugando. Lo que sigue se '
        'aplicará cuando activemos las compras dentro del juego.',
  ),
  _s(
    'Cómo se paga',
    'Las compras se harán únicamente con el sistema de facturación de Google Play. Verás el precio, con los '
        'impuestos que correspondan, y lo que recibes antes de confirmar. No recibimos ni guardamos los datos '
        'de tu tarjeta: los trata Google según sus propias condiciones.',
  ),
  _s(
    'Qué compras',
    'Monedas y objetos para usar solo dentro de {appName}. Son una licencia de uso: no tienen '
        'valor en dinero y no se pueden canjear, revender ni transferir. Se guardan en tu dispositivo; como '
        'no hay cuenta, borrar los datos o desinstalar puede hacer que se pierdan las monedas ya entregadas.',
  ),
  _s(
    'Compras con azar',
    'Si alguna compra entrega premios al azar, o monedas que sirvan para obtenerlos, las probabilidades se '
        'mostrarán antes de comprar y estarán en Ajustes, apartado Probabilidades.',
  ),
  _s(
    'Menores',
    'Si eres menor de edad, no compres sin permiso de tu madre, padre o representante. Google Play permite '
        'exigir autenticación antes de cada compra: actívala en los ajustes de la tienda.',
  ),
  _s(
    'Reembolsos',
    'Si algo que pagaste no llega o falla, escríbenos a {contact} con el número de pedido de '
        'Google Play. También puedes pedir el reembolso a Google Play según su política de reembolsos.',
  ),
  _s(
    'Derecho de retracto',
    'En las ventas a distancia, el artículo 47 de la Ley 1480 de 2011 reconoce el derecho de retracto, que '
        'se ejerce dentro de los 5 días hábiles siguientes a la compra, con las excepciones de la misma ley; '
        'entre ellas, los servicios que ya empezaron a prestarse con tu acuerdo. Cuando proceda, devolvemos '
        'el dinero sin descuentos y dentro del plazo legal vigente.',
  ),
  _s(
    'Retracto en otros países',
    'Cuando actives las compras, respetaremos el derecho de arrepentimiento de tu país. En Brasil, el '
        'Código de Defensa del Consumidor (artículo 49) da 7 días para arrepentirse de una compra a distancia. '
        'En la Unión Europea y el Reino Unido hay 14 días de desistimiento, que se pierden en el contenido '
        'digital cuando empiezas a usarlo con tu consentimiento expreso y reconoces esa pérdida.',
  ),
  _s(
    'Reversión del pago',
    'El artículo 51 de la Ley 1480 permite pedir la reversión del pago hecho por medios electrónicos si hubo '
        'fraude, no pediste la operación, no recibiste el producto, o llegó defectuoso o distinto. Tienes 5 '
        'días hábiles desde que lo supiste o debiste recibirlo para reclamarnos y avisar al emisor de tu '
        'medio de pago.',
  ),
  _s(
    'Tus derechos',
    'Nada de este texto limita los derechos que te dan las normas de protección al consumidor de tu país. En '
        'Colombia puedes acudir a la Superintendencia de Industria y Comercio.',
  ),
  _s('Contacto', '{contact}'),
]);

LegalDocument get adsPolicy => LegalDocument(tr('Anuncios'), [
  _s(
    'Estado actual',
    'Hoy el juego no muestra anuncios, no incluye código publicitario y no usa el identificador de '
        'publicidad. Lo que sigue se aplicará si los activamos.',
  ),
  _s(
    'Anuncios con recompensa',
    'Ver un anuncio será opcional: tú decides, sabrás antes qué ganas y la recompensa se entrega al terminar '
        'de verlo. Si cierras antes o no hay anuncio disponible, puede que no haya recompensa.',
  ),
  _s(
    'Quién los muestra',
    'Está previsto usar Google AdMob. Para mostrar y medir anuncios puede tratar el identificador de '
        'publicidad, la dirección IP y datos del dispositivo y de la interacción, según la política de '
        'privacidad de Google.',
  ),
  _s(
    'Tu elección',
    'Donde la ley lo exija, como en el Espacio Económico Europeo, el Reino Unido y Suiza, pediremos tu '
        'consentimiento antes y podrás cambiarlo después. En Android puedes restablecer o eliminar el '
        'identificador de publicidad desde los ajustes del teléfono.',
  ),
  _s(
    'Antes de activarlos',
    'Actualizaremos la Política de privacidad y la ficha de la tienda antes de publicar una versión con '
        'anuncios.',
  ),
  _s('Contacto', '{contact}'),
]);
