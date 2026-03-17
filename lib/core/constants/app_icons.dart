/// Percorsi di tutte le icone SVG del progetto.
///
/// Struttura cartelle:
///   assets/icons/
///     categories/   → categorie alimenti
///     nutrition/    → macronutrienti
///     nav/          → bottom navigation bar
///     meal_types/   → tipi pasto (colazione, pranzo, ecc.)
///     actions/      → azioni UI (aggiungi, elimina, cerca, ecc.)
///     status/       → stati (scaduto, in scadenza, successo, ecc.)
///     recipes/      → sezione ricette
///     profile/      → profilo utente
///     general/      → icone generiche
class AppIcons {
  AppIcons._();

  // ── Categorie alimenti ──────────────────────────────────────
  static const String carne = 'assets/icons/categories/carne.svg';
  static const String pesce = 'assets/icons/categories/pesce.svg';
  static const String verdure = 'assets/icons/categories/verdure.svg';
  static const String frutta = 'assets/icons/categories/frutta.svg';
  static const String cereali = 'assets/icons/categories/cereali.svg';
  static const String latticini = 'assets/icons/categories/latticini.svg';
  static const String legumi = 'assets/icons/categories/legumi.svg';
  static const String spezie = 'assets/icons/categories/spezie.svg';
  static const String altro = 'assets/icons/categories/altro.svg';

  /// Restituisce il path SVG per la categoria alimento.
  static String category(String cat) {
    switch (cat) {
      case 'Carne':
        return carne;
      case 'Pesce':
        return pesce;
      case 'Verdure':
        return verdure;
      case 'Frutta':
        return frutta;
      case 'Cereali':
        return cereali;
      case 'Latticini':
        return latticini;
      case 'Legumi':
        return legumi;
      case 'Spezie':
        return spezie;
      default:
        return altro;
    }
  }

  // ── Nutrizione ──────────────────────────────────────────────
  static const String calorie = 'assets/icons/nutrition/calorie.svg';
  static const String proteine = 'assets/icons/nutrition/proteine.svg';
  static const String carboidrati = 'assets/icons/nutrition/carboidrati.svg';
  static const String grassi = 'assets/icons/nutrition/grassi.svg';
  static const String fibre = 'assets/icons/nutrition/fibre.svg';

  // ── Navigazione (bottom bar) ────────────────────────────────
  static const String navDispensa = 'assets/icons/nav/dispensa.svg';
  static const String navRicette = 'assets/icons/nav/ricette.svg';
  static const String navHome = 'assets/icons/nav/home.svg';
  static const String navPianoPasti = 'assets/icons/nav/piano_pasti.svg';
  static const String navSpesa = 'assets/icons/nav/spesa.svg';
  static const String navProfilo = 'assets/icons/nav/profilo.svg';

  // ── Tipi pasto ──────────────────────────────────────────────
  static const String colazione = 'assets/icons/meal_types/colazione.svg';
  static const String spuntinoMattina =
      'assets/icons/meal_types/spuntino_mattina.svg';
  static const String pranzo = 'assets/icons/meal_types/pranzo.svg';
  static const String spuntinoPomeriggio =
      'assets/icons/meal_types/spuntino_pomeriggio.svg';
  static const String cena = 'assets/icons/meal_types/cena.svg';

  /// Restituisce il path SVG per il tipo pasto.
  static String mealType(String value) {
    switch (value) {
      case 'breakfast':
        return colazione;
      case 'morning_snack':
        return spuntinoMattina;
      case 'lunch':
        return pranzo;
      case 'afternoon_snack':
        return spuntinoPomeriggio;
      case 'dinner':
        return cena;
      default:
        return piatto;
    }
  }

  // ── Azioni UI ───────────────────────────────────────────────
  static const String cerca = 'assets/icons/actions/cerca.svg';
  static const String aggiungi = 'assets/icons/actions/aggiungi.svg';
  static const String elimina = 'assets/icons/actions/elimina.svg';
  static const String modifica = 'assets/icons/actions/modifica.svg';
  static const String scansiona = 'assets/icons/actions/scansiona.svg';
  static const String invia = 'assets/icons/actions/invia.svg';
  static const String aggiorna = 'assets/icons/actions/aggiorna.svg';
  static const String conferma = 'assets/icons/actions/conferma.svg';
  static const String cancella = 'assets/icons/actions/cancella.svg';
  static const String calendario = 'assets/icons/actions/calendario.svg';
  static const String torcia = 'assets/icons/actions/torcia.svg';
  static const String ai = 'assets/icons/actions/ai.svg';
  static const String salva = 'assets/icons/actions/salva.svg';
  static const String logout = 'assets/icons/actions/logout.svg';
  static const String notifiche = 'assets/icons/actions/notifiche.svg';
  static const String lingua = 'assets/icons/actions/lingua.svg';
  static const String premiumIcon = 'assets/icons/actions/premium.svg';
  static const String visibile = 'assets/icons/actions/visibile.svg';
  static const String nonVisibile = 'assets/icons/actions/non_visibile.svg';
  static const String rimuovi = 'assets/icons/actions/rimuovi.svg';
  static const String obiettivo = 'assets/icons/actions/obiettivo.svg';

  // ── Status ──────────────────────────────────────────────────
  static const String scaduto = 'assets/icons/status/scaduto.svg';
  static const String inScadenzaPresto =
      'assets/icons/status/in_scadenza_presto.svg';
  static const String inScadenza = 'assets/icons/status/in_scadenza.svg';
  static const String fresco = 'assets/icons/status/fresco.svg';
  static const String successo = 'assets/icons/status/successo.svg';
  static const String celebrazione = 'assets/icons/status/celebrazione.svg';
  static const String avviso = 'assets/icons/status/avviso.svg';

  // ── Ricette ─────────────────────────────────────────────────
  static const String chef = 'assets/icons/recipes/chef.svg';
  static const String ingredienti = 'assets/icons/recipes/ingredienti.svg';
  static const String passaggi = 'assets/icons/recipes/passaggi.svg';
  static const String infoBase = 'assets/icons/recipes/info_base.svg';
  static const String tag = 'assets/icons/recipes/tag.svg';

  // ── Profilo ─────────────────────────────────────────────────
  static const String avatar = 'assets/icons/profile/avatar.svg';
  static const String gratuito = 'assets/icons/profile/gratuito.svg';
  static const String saluto = 'assets/icons/profile/saluto.svg';

  // ── Generale ────────────────────────────────────────────────
  static const String piatto = 'assets/icons/general/piatto.svg';
  static const String carrello = 'assets/icons/general/carrello.svg';
  static const String data = 'assets/icons/general/data.svg';
  static const String ristorante = 'assets/icons/general/ristorante.svg';
  static const String preferiti = 'assets/icons/general/preferiti.svg';
}
