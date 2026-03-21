/// Percorsi di tutte le icone PNG del progetto.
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
  static const String carne = 'assets/icons/categories/carne.png';
  static const String pesce = 'assets/icons/categories/pesce.png';
  static const String verdure = 'assets/icons/categories/verdure.png';
  static const String frutta = 'assets/icons/categories/frutta.png';
  static const String cereali = 'assets/icons/categories/cereali.png';
  static const String latticini = 'assets/icons/categories/latticini.png';
  static const String legumi = 'assets/icons/categories/legumi.png';
  static const String spezie = 'assets/icons/categories/spezie.png';
  static const String altro = 'assets/icons/categories/altro.png';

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
  static const String calorie = 'assets/icons/nutrition/calorie.png';
  static const String proteine = 'assets/icons/nutrition/proteine.png';
  static const String carboidrati = 'assets/icons/nutrition/carboidrati.png';
  static const String grassi = 'assets/icons/nutrition/grassi.png';
  static const String fibre = 'assets/icons/nutrition/fibre.png';

  // ── Navigazione (bottom bar) ────────────────────────────────
  static const String navDispensa = 'assets/icons/nav/dispensa.png';
  static const String navRicette = 'assets/icons/nav/ricette.png';
  static const String navHome = 'assets/icons/nav/home.png';
  static const String navPianoPasti = 'assets/icons/nav/piano_pasti.png';
  static const String navSpesa = 'assets/icons/nav/spesa.png';
  static const String navProfilo = 'assets/icons/nav/profilo.png';

  // ── Tipi pasto ──────────────────────────────────────────────
  static const String colazione = 'assets/icons/meal_types/colazione.png';
  static const String spuntinoMattina =
      'assets/icons/meal_types/spuntino_mattina.png';
  static const String pranzo = 'assets/icons/meal_types/pranzo.png';
  static const String spuntinoPomeriggio =
      'assets/icons/meal_types/spuntino_pomeriggio.png';
  static const String cena = 'assets/icons/meal_types/cena.png';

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
  static const String cerca = 'assets/icons/actions/cerca.png';
  static const String aggiungi = 'assets/icons/actions/aggiungi.png';
  static const String elimina = 'assets/icons/actions/elimina.png';
  static const String modifica = 'assets/icons/actions/modifica.png';
  static const String scansiona = 'assets/icons/actions/scansiona.png';
  static const String invia = 'assets/icons/actions/invia.png';
  static const String aggiorna = 'assets/icons/actions/aggiorna.png';
  static const String conferma = 'assets/icons/actions/conferma.png';
  static const String cancella = 'assets/icons/actions/cancella.png';
  static const String calendario = 'assets/icons/actions/calendario.png';
  static const String torcia = 'assets/icons/actions/torcia.png';
  static const String ai = 'assets/icons/actions/ai.png';
  static const String salva = 'assets/icons/actions/salva.png';
  static const String logout = 'assets/icons/actions/logout.png';
  static const String notifiche = 'assets/icons/actions/notifiche.png';
  static const String lingua = 'assets/icons/actions/lingua.png';
  static const String premiumIcon = 'assets/icons/actions/premium.png';
  static const String visibile = 'assets/icons/actions/visibile.png';
  static const String nonVisibile = 'assets/icons/actions/non_visibile.png';
  static const String rimuovi = 'assets/icons/actions/rimuovi.png';
  static const String obiettivo = 'assets/icons/actions/obiettivo.png';

  // ── Status ──────────────────────────────────────────────────
  static const String scaduto = 'assets/icons/status/scaduto.png';
  static const String inScadenzaPresto =
      'assets/icons/status/in_scadenza_presto.png';
  static const String inScadenza = 'assets/icons/status/in_scadenza.png';
  static const String fresco = 'assets/icons/status/fresco.png';
  static const String successo = 'assets/icons/status/successo.png';
  static const String celebrazione = 'assets/icons/status/celebrazione.png';
  static const String avviso = 'assets/icons/status/avviso.png';

  // ── Ricette ─────────────────────────────────────────────────
  static const String chef = 'assets/icons/recipes/chef.png';
  static const String ingredienti = 'assets/icons/recipes/ingredienti.png';
  static const String passaggi = 'assets/icons/recipes/passaggi.png';
  static const String infoBase = 'assets/icons/recipes/info_base.png';
  static const String tag = 'assets/icons/recipes/tag.png';

  // ── Profilo ─────────────────────────────────────────────────
  static const String avatar = 'assets/icons/profile/avatar1.png';
  static const String avatar1 = 'assets/icons/profile/avatar1.png';
  static const String avatar2 = 'assets/icons/profile/avatar2.png';
  static const String avatar3 = 'assets/icons/profile/avatar3.png';
  static const String avatar4 = 'assets/icons/profile/avatar4.png';
  static const String gratuito = 'assets/icons/profile/gratuito.png';
  static const String saluto = 'assets/icons/profile/saluto.png';

  /// Restituisce il path dell'avatar in base all'indice (0-3).
  static String avatarByIndex(int index) {
    switch (index) {
      case 1:
        return avatar2;
      case 2:
        return avatar3;
      case 3:
        return avatar4;
      default:
        return avatar1;
    }
  }

  // ── Generale ────────────────────────────────────────────────
  static const String piatto = 'assets/icons/general/piatto.png';
  static const String carrello = 'assets/icons/general/carrello.png';
  static const String data = 'assets/icons/general/data.png';
  static const String ristorante = 'assets/icons/general/ristorante.png';
  static const String preferiti = 'assets/icons/general/preferiti.png';
}
