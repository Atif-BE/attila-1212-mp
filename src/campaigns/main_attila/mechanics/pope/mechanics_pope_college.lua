----------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: POPE COLLEGE OF CARDINALS
-- 	By: DETrooper, revived 2026
--
----------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------
-- The College of Cardinals is a roster of named cardinals, seeded with the cardinals of 1212. Each cardinal supports a faction: the Roman Curia
-- (the Papal States) by default, or a Catholic realm whose cause he has taken up - supporting a realm does not mean he comes from it. Factions win
-- cardinals over with gifts or pressure. When the Pope's time is up (historical dates in mechanics_pope.lua), the College elects his successor:
-- cardinals of the Curia vote for the Curia's candidate (the next Pope of POPE_LIST), the others for the leading cardinal of the realm they
-- support. Three candidates: the Curia's and those of two realms (senior men of the Curia stand in places no realm takes); the cardinals of
-- the other realms vote for one of the three. If a realm's candidate gets the most votes, he becomes Pope and that realm has the Pope's
-- backing until the next election.

COLLEGE_OF_CARDINALS_SIZE = 16; -- The Pope names a new cardinal once a year while the College is smaller than this.
COLLEGE_OF_CARDINALS_MAX_SIZE = 20; -- Never more, with realms' priests and extra cardinals named against a realm that holds a third of the College.
COLLEGE_OF_CARDINALS_MAX_PARTY_CANDIDATES = 2; -- Realms whose leading cardinal stands against the Curia's candidate (most cardinals, then favour, regions, a draw).
COLLEGE_OF_CARDINALS_MIN_RANK = 3; -- A priest of this level can be named cardinal (2026-11-06; 5 before, the rank of vanilla's bishop trait).
COLLEGE_OF_CARDINALS_NOMINEE_CHANCE = 25; -- Percent of new cardinals named at a realm's request instead of from the Curia.
COLLEGE_OF_CARDINALS_NOMINEE_MIN_FAVOUR = 7; -- Papal favour a realm needs for the Pope to name a cardinal at its request.
-- A cardinal of a human player's cause who dies has this percent chance of leaving a protege, who supports the player. He takes the Pope's next
-- yearly appointment while the College has a free seat (under COLLEGE_OF_CARDINALS_MAX_SIZE), ahead of a realm's nominee and the extra Curia man.
COLLEGE_OF_CARDINALS_PROTEGE_CHANCE = 50;
-- Each year a realm's best priest of level COLLEGE_OF_CARDINALS_MIN_RANK or more who isn't a cardinal may be raised to the College: this percent
-- at that level, and COLLEGE_OF_CARDINALS_PRIEST_LEVEL_CHANCE more for each level above. Not while the realm has as many priest-cardinals as
-- its imperium level (1-7) allows (COLLEGE_OF_CARDINALS_PRIEST_MAX_BY_IMPERIUM: a great realm can fill much of the College with its own men),
-- nor when the College is full (COLLEGE_OF_CARDINALS_MAX_SIZE). He supports his own realm and can't be won away, but another realm may force
-- him out (Get_Approach_Pope_College: unseat); he is never raised again.
COLLEGE_OF_CARDINALS_PRIEST_CHANCE = 30;
COLLEGE_OF_CARDINALS_PRIEST_LEVEL_CHANCE = 10;
COLLEGE_OF_CARDINALS_PRIEST_FAVOUR_CHANCE = 3; -- 2026-11-14: percentage points for each papal favour point above 5; no penalty below 5.
COLLEGE_OF_CARDINALS_PRIEST_MAX_BY_IMPERIUM = {3, 6, 9, 12, 15, 15, 15};
COLLEGE_OF_CARDINALS_NEW_MIN_AGE = 40; -- Age of a newly named cardinal.
COLLEGE_OF_CARDINALS_NEW_MAX_AGE = 60;
COLLEGE_OF_CARDINALS_NEW_MIN_YEARS = 5; -- Years he lives after being named.
COLLEGE_OF_CARDINALS_NEW_MAX_YEARS = 25;
-- Agents a realm may recruit: the DB table fame_levels (compbuild) gives every realm the same priest, spy and assassin caps for its imperium,
-- players and the AI alike (2026-11-15). Before, a human player also had PLAYER_PRIEST_BUNDLE.."<fame level>", which raised his priest cap
-- above the AI's: it is no longer applied, and Add_Player_Priest_Listeners_Pope_College takes it off old saves (the records stay in the DB,
-- with no effect, so such a save still loads). POPE_MAX_FAME_LEVEL is the highest level fame_levels counts (0-7).
PLAYER_PRIEST_BUNDLE = "mk_bundle_player_priests_";
POPE_MAX_FAME_LEVEL = 7;

-- Winning a cardinal's support.
-- 2026-11-04: gifts 3000 dearer and 10% likelier than before (6000/4000/3000, 70/50/25/10).
COLLEGE_OF_CARDINALS_GIFT_COST = {["bishop"] = 9000, ["priest"] = 7000, ["deacon"] = 6000};
COLLEGE_OF_CARDINALS_GIFT_CHANCE = {["worldly"] = 80, ["timid"] = 60, ["stern"] = 35, ["pious"] = 20};
COLLEGE_OF_CARDINALS_PRESSURE_CHANCE = {["timid"] = 70, ["worldly"] = 40, ["stern"] = 15, ["pious"] = 10};
COLLEGE_OF_CARDINALS_FAVOUR_CHANCE = 3; -- Gifts: percent per point of papal favour above 5 (or below).
COLLEGE_OF_CARDINALS_RIVAL_PENALTY = 30; -- Percent less if he already supports another realm...
-- ...and this percent less for every region that realm holds, at most REGION_HOLD_MAX: a great realm's cardinals are steadier, never safe.
-- The Curia's attempts to win one back (Curia_Influence_Pope_College) have the same percent less.
COLLEGE_OF_CARDINALS_REGION_HOLD = 2;
COLLEGE_OF_CARDINALS_REGION_HOLD_MAX = 30;
COLLEGE_OF_CARDINALS_PLAYER_HOLD = 30; -- ...and this percent less again for a human player's cardinals, on top of that cap (buff the player, not nerf the AI).
COLLEGE_OF_CARDINALS_LOYAL_YEARS = 1; -- ...who can approach him only this often (a cardinal of the Curia: once a year too).
COLLEGE_OF_CARDINALS_HELD_COST = 8; -- Gifts cost this percent more for every cardinal already supporting the realm...
COLLEGE_OF_CARDINALS_HELD_CHANCE = 2; -- ...and gifts and pressure have this percent less chance, but only once the Curia has no more than
COLLEGE_OF_CARDINALS_CURIA_SHARE = 3; -- 1 in this many of the College (2026-11-06: regular chances until the Curia is close to being outnumbered).
COLLEGE_OF_CARDINALS_MIN_CHANCE = 5; -- No approach has less chance than this...
COLLEGE_OF_CARDINALS_PRESSURE_HOME_MIN_CHANCE = 10; -- ...or, for pressure by a realm that holds his home region, than this.
COLLEGE_OF_CARDINALS_UNSEAT_MAX_CHANCE = 60; -- Forcing a cardinal out of the College needs no leverage, but never has more chance than this.
COLLEGE_OF_CARDINALS_PENSION = 300; -- Gold a year for each cardinal supporting a human player, paid every turn (its own priests cost nothing; 2026-11-08: 500 before). AI realms pay none.
-- Percent chance that a cardinal won by pressure votes with the Curia instead of for the realm that coerced him.
COLLEGE_OF_CARDINALS_COERCED_DESERTION = {["pious"] = 50, ["stern"] = 50, ["timid"] = 25, ["worldly"] = 25};

-- The roads to the Papacy (2026-11-09, after the playstyle tests in sim_college.lua).
COLLEGE_OF_CARDINALS_PRESSURE_LEVERAGE_BONUS = 40; -- Strong-arming: percent added to Apply Pressure, which needs his home held or an army standing in it.
COLLEGE_OF_CARDINALS_COERCED_MIN_YEARS = 5; -- A cardinal a player won by pressure goes back to the Curia after this many years...
COLLEGE_OF_CARDINALS_COERCED_MAX_YEARS = 10; -- ...to this many.
COLLEGE_OF_CARDINALS_EXTRA_APPROACH_IMPERIUM = 5; -- Great wealth: a human player of this imperium or higher has a second approach with gifts each turn.
COLLEGE_OF_CARDINALS_DEVOUT_FAVOUR = 9; -- The pious road: a human player with this papal favour or more...
COLLEGE_OF_CARDINALS_DEVOUT_PRIESTS = 2; -- ...has this many tries a year to raise a priest, and a full College makes room by retiring its longest-serving man of the Curia.

-- Each Catholic AI realm's yearly chance to try gifts: base + per point of favour above 5 + per region above the free ones, capped.
COLLEGE_OF_CARDINALS_AI_BASE_CHANCE = 4;
COLLEGE_OF_CARDINALS_AI_FAVOUR_CHANCE = 2;
COLLEGE_OF_CARDINALS_AI_REGION_CHANCE = 2;
COLLEGE_OF_CARDINALS_AI_FREE_REGIONS = 2;
COLLEGE_OF_CARDINALS_AI_MAX_CHANCE = 12;
COLLEGE_OF_CARDINALS_AI_FAVOUR_BALANCE = 5; -- Percent a turn: an AI realm's favour of 8+ falls by 1, of 2 or less rises by 1.

-- The Curia every RECLAIM_TURNS turns: tries to win back a cardinal from the realm with the least papal favour that has one, but only while
-- it has RECLAIM_MAX_CURIA cardinals or fewer of its own (so cardinals bought away from it aren't won straight back).
COLLEGE_OF_CARDINALS_RECLAIM_TURNS = 3;
COLLEGE_OF_CARDINALS_RECLAIM_CHANCE = 25;
COLLEGE_OF_CARDINALS_RECLAIM_MAX_CURIA = 6;
-- Which of the realm's cardinals it goes after first: the one most loyal to the Church.
COLLEGE_OF_CARDINALS_RECLAIM_TARGET = {["pious"] = 4, ["stern"] = 3, ["timid"] = 2, ["worldly"] = 1};

-- What cardinals and the Pope give a realm.
COLLEGE_OF_CARDINALS_INTERCESSION_MIN = 2; -- Cardinals needed to plead against an excommunication for low favour (once per Pope).
COLLEGE_OF_CARDINALS_FRIENDS_BUNDLE = "mk_bundle_college_friends_"; -- _1 (1 cardinal), _2 (2-3), _3 (4+).
PAPAL_BACKING_BUNDLE = "mk_bundle_papal_backing";
-- The Pope himself costs nothing to keep: no gift on his accession and no salary (2026-11-12; were 5000 gold through a dilemma, and
-- 2000 a year). Only the cardinals' pensions are paid.
POPE_BACKING_FAVOUR_GAIN = 5; -- Papal favour a realm gains when the Pope comes to support it (up to MAX_POPE_FAVOUR); it can't fall while he does.
-- A player whose cardinals vote for another realm's candidate, who is then elected: the new Pope remembers it, and the realm he supports is
-- friendlier to the player for some years. Attila has no effect for relations with one faction, so its AI is pushed towards this stance.
COLLEGE_BACKED_WINNER_FAVOUR = 1;
COLLEGE_GOODWILL_STANCE = "CAI_STRATEGIC_STANCE_VERY_FRIENDLY";
COLLEGE_GOODWILL_YEARS = 5;
-- When the See falls vacant, a Catholic AI realm with COLLEGE_VOTE_OFFER_MIN_CARDINALS or more cardinals may offer a player who stands a
-- candidate its cardinals' votes in this election (every ballot until a Pope is elected) for COLLEGE_VOTE_OFFER_COST_PER_CARDINAL gold for each
-- of them, paid to that realm. There is a dilemma for each number of cardinals (COLLEGE_VOTE_OFFER_DILEMMA_PREFIX..n, n from
-- COLLEGE_VOTE_OFFER_MIN_CARDINALS to COLLEGE_OF_CARDINALS_MAX_SIZE, build.py): its text gives the cardinals and the price, and its payload
-- takes the gold; the script pays the realm. A dilemma's text can't name a realm, so the message before it does. Don't write the name into
-- the dilemma panel as it opens: that crashed the game on every offer turn (5 of 5; 2 of 2 clean without it, 2026-11-06). The realm with the
-- most cardinals offers, not one at war with the player; one offer an election, COLLEGE_VOTE_OFFER_CHANCE percent of the time, and only if
-- the player can pay.
COLLEGE_VOTE_OFFER_DILEMMA_PREFIX = "mk_dilemma_college_vote_offer_";
COLLEGE_VOTE_OFFER_COST_PER_CARDINAL = 3000;
COLLEGE_VOTE_OFFER_MIN_CARDINALS = 2;
COLLEGE_VOTE_OFFER_CHANCE = 100; -- Every vacancy.

-- A Pope who supports a player will preach a crusade at his request, once per Pope, against a faction holding one of the crusade cities
-- (CRUSADE_REGIONS) that is of a crusade religion (CRUSADE_TARGET_RELIGIONS) or a Catholic realm he has excommunicated, or against any
-- other realm he has excommunicated (aimed at its capital).
POPE_CRUSADE_REQUESTED = 0; -- CURRENT_POPE when the player last had the Pope call a crusade.
POPE_CRUSADE_WAIT_YEARS = 3; -- Not until this long after the last crusade ended (LAST_CRUSADE_END_TURN): 6 turns at 2 a year, 12 at 4.
CRUSADE_ARMY_BUNDLE_EXCOMMUNICATED = "mk_bundle_army_crusade_excommunicated"; -- Joining a crusade against a Catholic: no penalty against Catholics.

-- The Pope himself can't be won with gifts or pressure like a cardinal. A realm may try to bribe him once and threaten him once per Pope;
-- if either works he supports it (the Pope's backing) for the rest of his reign.
POPE_BRIBE_COST = 20000; -- Only paid if he accepts.
POPE_BRIBE_CHANCE = 15;
POPE_BRIBE_FAVOUR_LOSS = 5; -- If he refuses.
POPE_THREAT_CHANCE_PER_REGION = 5; -- Percent per region the realm holds...
POPE_THREAT_MIN_CHANCE = 5;
POPE_THREAT_MAX_CHANCE = 40; -- ...at most. If he defies the threat, the chance of excommunication is 100 minus this chance (60-95%).

-- A realm may also send assassins after the Pope, once per Pope, never while he supports it or the See is vacant. The chance is
-- POPE_ASSASSINATION_CHANCE_PER_REGION for each region the realm holds, plus its assassins and spies (Count_Assassination_Agents_Pope_College):
-- each of level POPE_ASSASSINATION_AGENT_MIN_LEVEL up to POPE_ASSASSINATION_AGENT_HIGH_LEVEL - 1 adds _PER_ASSASSIN or _PER_SPY, each of
-- level POPE_ASSASSINATION_AGENT_HIGH_LEVEL or more _PER_HIGH_ASSASSIN or _PER_HIGH_SPY (2026-11-15; before, only spies of level 5 or more
-- counted, 15 each). At most POPE_ASSASSINATION_MAX_CHANCE. If they succeed he dies unsuspected and the See falls vacant.
-- If they fail the realm loses papal favour, Catholic realms think less of it for some years (an effect bundle), and the Pope may excommunicate
-- it; from imperium level POPE_ASSASSINATION_MILD_LEVEL a failure costs less (the milder bundle and excommunication chance). The relations
-- are the bundles' values (build.py), shown in the tooltip.
POPE_ASSASSINATION_CHANCE_PER_REGION = 1;
POPE_ASSASSINATION_AGENT_MIN_LEVEL = 2;
POPE_ASSASSINATION_AGENT_HIGH_LEVEL = 5;
POPE_ASSASSINATION_CHANCE_PER_ASSASSIN = 10;
POPE_ASSASSINATION_CHANCE_PER_HIGH_ASSASSIN = 20;
POPE_ASSASSINATION_CHANCE_PER_SPY = 5;
POPE_ASSASSINATION_CHANCE_PER_HIGH_SPY = 10;
POPE_ASSASSINATION_MAX_CHANCE = 60;
POPE_IMPERIUM_MAX_LEVEL = 7;
POPE_ASSASSINATION_MILD_LEVEL = 6;
POPE_ASSASSINATION_FAVOUR_LOSS = 1;
POPE_ASSASSINATION_BUNDLE = {["normal"] = "mk_bundle_pope_assassination_failed", ["mild"] = "mk_bundle_pope_assassination_failed_mild"};
POPE_ASSASSINATION_RELATIONS = {["normal"] = 20, ["mild"] = 10};
POPE_ASSASSINATION_BUNDLE_YEARS = 5;
POPE_ASSASSINATION_EXCOMMUNICATION = {["normal"] = 10, ["mild"] = 5};

-- Regnal names. A new Pope takes a name and the next number for it: POPE_REGNAL_COUNT_1212 is the highest number each name had reached by
-- 1212 (counting the antipopes and miscounts history counted: John XXI, Martin IV, Benedict XI, Boniface VIII came next), and Popes elected
-- in the campaign carry it on. The game has a numbered name only for the Popes of POPE_LIST and POPE_REGNAL_EXTRA_KEYS.
POPE_REGNAL_COUNT_1212 = {["Innocentius"] = 3, ["Honorius"] = 2, ["Gregorius"] = 8, ["Coelestinus"] = 3, ["Alexander"] = 3, ["Urbanus"] = 3,
	["Clemens"] = 3, ["Ioannes"] = 20, ["Nicolaus"] = 2, ["Martinus"] = 3, ["Bonifatius"] = 7, ["Benedictus"] = 10, ["Eugenius"] = 3,
	["Callistus"] = 2, ["Pius"] = 1, ["Paulus"] = 1, ["Xystus"] = 3, ["Hadrianus"] = 4};
POPE_REGNAL_EXTRA_KEYS = {["Hadrianus V"] = "names_name_2147380396"};

-- Elections: two-thirds of the votes elect (Licet de vitanda, 1179). Without them the See stays vacant and the College votes again every
-- turn; cardinals for a trailing candidate may go over to the front-runner. After CONCLAVE_LOCK_IN_YEARS the most votes decide; while first
-- place is tied there is no front-runner and nobody is elected, so the College votes again every turn until one man leads. When a
-- Pope dies the See falls vacant at once and the first ballot is held at the start of the next turn, so the realms have a turn to win
-- cardinals first. A cardinal whose realm stands no candidate backs the Curia's candidate CONCLAVE_STRAY_CURIA_CHANCE percent of the time,
-- otherwise one of the realms' candidates at random.
CONCLAVE_ACCESSION_CHANCE = 25;
CONCLAVE_STRAY_CURIA_CHANCE = 50;
CONCLAVE_LOCK_IN_YEARS = 3;

-- Natures of cardinals the roster doesn't set and the Pope names, picked evenly from this list: 25% pious, 25% worldly, 33% timid, 17% stern.
COLLEGE_OF_CARDINALS_NATURES = {"pious", "pious", "pious", "worldly", "worldly", "worldly", "timid", "timid", "timid", "timid", "stern", "stern"};

-- Suburbicarian sees, titular churches and deaconries of the 13th century.
COLLEGE_OF_CARDINALS_TITLES = {
	["bishop"] = {"Ostia e Velletri", "Porto e Santa Rufina", "Albano", "Frascati", "Palestrina", "Sabina"},
	["priest"] = {"S. Sabina", "S. Marco", "S. Prassede", "S. Pudenziana", "S. Cecilia", "S. Lorenzo in Lucina", "S. Lorenzo in Damaso",
		"SS. Giovanni e Paolo", "S. Anastasia", "S. Stefano al Monte Celio", "S. Croce in Gerusalemme", "S. Eusebio", "SS. Silvestro e Martino",
		"S. Crisogono", "SS. XII Apostoli", "S. Prisca", "S. Clemente", "S. Marcello", "S. Pietro in Vincoli", "S. Susanna", "S. Balbina",
		"S. Sisto", "SS. Quattro Coronati", "S. Maria in Trastevere", "S. Vitale"},
	["deacon"] = {"S. Nicola in Carcere", "SS. Sergio e Bacco", "S. Giorgio in Velabro", "SS. Cosma e Damiano", "S. Maria in Cosmedin",
		"S. Teodoro", "S. Adriano", "S. Maria in Portico", "S. Angelo in Pescheria", "S. Eustachio", "S. Maria in Aquiro", "S. Maria in Via Lata",
		"S. Lucia in Septisolio", "S. Maria Nuova", "SS. Vito e Modesto", "S. Agata"}
};

-- Names for cardinals the Pope names during the game (13th-century churchmen's names). Display only.
COLLEGE_OF_CARDINALS_NEW_NAMES = {
	"Giacomo", "Ottone", "Raniero", "Stefano", "Tommaso", "Goffredo", "Sinibaldo", "Rinaldo", "Gil", "Corrado",
	"Oliviero", "Nicola", "Pietro", "Giovanni", "Romano", "Riccardo", "Ottobono", "Uberto", "Annibaldo", "Guglielmo",
	"Matteo", "Ugo", "Simone", "Bentivenga", "Ancher", "Gerardo", "Latino", "Benedetto", "Bernardo", "Comes"
};

-- Homes for cardinals of the Curia named during the game. Rome is listed more often: most came from Rome and Latium.
COLLEGE_OF_CARDINALS_ITALIAN_HOMES = {"att_reg_italia_roma", "att_reg_italia_roma", "att_reg_italia_roma", "att_reg_italia_neapolis",
	"att_reg_italia_fiorentia", "att_reg_liguria_genua", "att_reg_liguria_mediolanum", "att_reg_venetia_ravenna", "att_reg_venetia_verona"};

-- The College at the start (1212). Electors of 1216 minus those named after 1212 (1216 papal election, Wikipedia); titles as held in 1212 where
-- known (Pelagius was still Cardinal-priest of S. Cecilia). Ages are estimates; deaths marked ~ are approximate (see NOTES).
-- pope = index in POPE_LIST of the Pope he became: the Curia's own man, who cannot be won over.
-- support = the realm whose cause he has taken up at the start (otherwise the Curia's): Ruggiero, archbishop of Benevento and of the San Severino
-- barons of the Regno, for Sicily; Robert of Courson (a Paris master) and Stephen Langton (in exile in France, kept out of England by King John)
-- for France.
COLLEGE_OF_CARDINALS_ROSTER_1212 = {
	{name = "Nicola de Romanis", order = "bishop", title = "Frascati", home = "att_reg_italia_roma", age = 55, died = 1218, nature = "timid"},
	{name = "Ugolino dei Conti di Segni", order = "bishop", title = "Ostia e Velletri", home = "att_reg_italia_roma", age = 54, died = 1241, nature = "stern", pope = 3},
	{name = "Guido Papareschi", order = "bishop", title = "Palestrina", home = "att_reg_italia_roma", age = 60, died = 1221},
	{name = "Benedetto", order = "bishop", title = "Porto e Santa Rufina", home = "att_reg_italia_roma", age = 60, died = 1216},
	{name = "Cinzio Cenci", order = "priest", title = "S. Lorenzo in Lucina", home = "att_reg_italia_roma", age = 62, died = 1217}, -- ~
	{name = "Cencio Savelli", order = "priest", title = "SS. Giovanni e Paolo", home = "att_reg_italia_roma", age = 63, died = 1227, nature = "pious", pope = 2},
	{name = "Pelagio Galvani", order = "priest", title = "S. Cecilia", home = "att_reg_gallaecia_bracara", age = 47, died = 1230, nature = "stern"},
	{name = "Gregorio", order = "priest", title = "S. Anastasia", home = "att_reg_italia_roma", age = 55, died = 1218}, -- ~
	{name = "Robert of Courson", order = "priest", title = "S. Stefano al Monte Celio", home = "att_reg_britannia_inferior_lindum", age = 47, died = 1219, nature = "pious", support = "mk_fact_france"},
	{name = "Peter of Benevento", order = "priest", title = "S. Lorenzo in Damaso", home = "att_reg_italia_neapolis", age = 45, died = 1219},
	{name = "Ruggiero di San Severino", order = "priest", title = "S. Eusebio", home = "att_reg_italia_neapolis", age = 62, died = 1221, support = "mk_fact_sicily"},
	{name = "Leone Brancaleone", order = "priest", title = "S. Croce in Gerusalemme", home = "att_reg_italia_fiorentia", age = 50, died = 1230},
	{name = "Guala Bicchieri", order = "priest", title = "SS. Silvestro e Martino", home = "att_reg_liguria_segusio", age = 62, died = 1227, nature = "worldly"},
	{name = "Stephen Langton", order = "priest", title = "", home = "att_reg_britannia_inferior_lindum", age = 62, died = 1228, nature = "stern", support = "mk_fact_france"},
	{name = "Pietro Sasso", order = "priest", title = "S. Pudenziana", home = "att_reg_italia_roma", age = 55, died = 1219},
	{name = "Giovanni Colonna", order = "deacon", title = "SS. Cosma e Damiano", home = "att_reg_italia_roma", age = 42, died = 1245},
	{name = "Guido Pierleone", order = "deacon", title = "S. Nicola in Carcere", home = "att_reg_italia_roma", age = 50, died = 1228}, -- ~
	{name = "Ottaviano dei Conti di Segni", order = "deacon", title = "SS. Sergio e Bacco", home = "att_reg_italia_roma", age = 45, died = 1234},
	{name = "Bertrando", order = "deacon", title = "S. Giorgio in Velabro", home = "att_reg_italia_roma", age = 45, died = 1218} -- ~
};

-- Names of the Popes of POPE_LIST before their election, shown for the Curia's candidate when he isn't in the College roster.
POPE_NAMES_BEFORE_ELECTION = {
	["Innocentius III"] = "Lotario dei Conti di Segni", ["Honorius III"] = "Cencio Savelli", ["Gregorius IX"] = "Ugolino dei Conti di Segni",
	["Coelestinus IV"] = "Goffredo da Castiglione", ["Innocentius IV"] = "Sinibaldo Fieschi", ["Alexander IV"] = "Rinaldo dei Conti di Segni",
	["Urbanus IV"] = "Jacques Pantaleon", ["Clemens IV"] = "Guy Foucois", ["Gregorius X"] = "Teobaldo Visconti", ["Innocentius V"] = "Pierre de Tarentaise",
	["Ioannes XXI"] = "Pedro Juliao", ["Nicolaus III"] = "Giovanni Gaetano Orsini", ["Martinus IV"] = "Simon de Brion", ["Honorius IV"] = "Giacomo Savelli",
	["Nicolaus IV"] = "Girolamo Masci", ["Coelestinus V"] = "Pietro da Morrone", ["Bonifatius VIII"] = "Benedetto Caetani"
};

-- Cardinal id -> {name, order, title, home, age, appointed, death_turn, support, nature, cqi, pope, approached, hostile, coerced, coerced_until}.
COLLEGE_OF_CARDINALS = {};
COLLEGE_OF_CARDINALS_NEXT_ID = 1;
COLLEGE_OF_CARDINALS_ROSTER_SEEDED = false;
COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN = -100;
COLLEGE_OF_CARDINALS_LAST_RECLAIM_TURN = -100; -- The Curia's last attempt to win back a cardinal (COLLEGE_OF_CARDINALS_RECLAIM_TURNS).
COLLEGE_OF_CARDINALS_ENVOY = {}; -- Faction -> turn of its envoy's last approach (gifts, or forcing a man out).
COLLEGE_OF_CARDINALS_ENVOY_COUNT = {}; -- Faction -> how many approaches its envoy made on that turn (Get_Approach_Limit_Pope_College).
COLLEGE_OF_CARDINALS_PRESSURE_TURN = {}; -- Faction -> turn it last applied pressure, which has its own approach each turn.
COLLEGE_OF_CARDINALS_UNSEATED = {}; -- Priest cqi -> turn he gave up his seat under another realm's pressure; never raised to the College again.
COLLEGE_OF_CARDINALS_INTERCESSION = {}; -- Faction -> CURRENT_POPE when its cardinals last pleaded for it.
COLLEGE_OF_CARDINALS_PROTEGES = {}; -- Human faction -> proteges waiting for the Pope to name a cardinal.
POPE_BRIBE_TRIED = {}; -- Faction -> CURRENT_POPE when it tried to bribe the Pope.
POPE_THREAT_TRIED = {}; -- Faction -> CURRENT_POPE when it tried to threaten the Pope.
POPE_ASSASSINATION_TRIED = {}; -- Faction -> CURRENT_POPE when it sent assassins after the Pope.
POPE_ASSASSINATION_SUCCESSION = ""; -- MP: succession pending.
COLLEGE_GOODWILL = {}; -- Realm whose candidate the player helped elect -> the turn its goodwill to the player ends (Reward_Backing_Winner_Pope_College).
COLLEGE_VOTE_OFFER = ""; -- The realm whose offer of votes waits for the player's answer...
COLLEGE_VOTE_OFFER_TURN = 0; -- ...the vacancy (CONCLAVE_VACANCY_TURN) it is for...
COLLEGE_VOTE_OFFER_CARDINALS = 0; -- ...and the cardinals it sells (the price is COLLEGE_VOTE_OFFER_COST_PER_CARDINAL for each).
COLLEGE_VOTE_PLEDGE = {}; -- Realm -> the vacancy (CONCLAVE_VACANCY_TURN) whose ballots its cardinals sold to the player.
COLLEGE_VOTE_PLEDGE_BUYER = {};
COLLEGE_VOTE_OFFER_MP = {};
COLLEGE_VOTE_OFFERED_MP = {};
CONCLAVE_MP_VOTES = {};
POPE_REGNAL_COUNT = {}; -- Regnal name -> the highest number taken so far (filled from POPE_REGNAL_COUNT_1212 when empty).

-- An election waiting for the player's vote: Rome's candidate and the late Pope. "" when none.
CONCLAVE_PENDING_NAME = "";
CONCLAVE_PENDING_AGE = 0;
CONCLAVE_PENDING_LATE_POPE = "";

-- A vacancy: the Pope has died and no candidate has won two-thirds yet. The turn it began (0 = none), the Curia's candidate, the last ballot's
-- turn, the ballots held so far, and the cardinals who went over to a front-runner (cardinal id -> faction key, or the Papal States for the
-- Curia's candidate).
CONCLAVE_VACANCY_TURN = 0;
CONCLAVE_VACANCY_NAME = "";
CONCLAVE_VACANCY_AGE = 0;
CONCLAVE_LAST_BALLOT_TURN = -100;
CONCLAVE_BALLOTS = 0;
CONCLAVE_ACCESSION = {};
CONCLAVE_STRAY = {}; -- Cardinal id -> whom he backs while his realm stands no candidate in this vacancy (as CONCLAVE_ACCESSION).
CONCLAVE_TIE_ROLL = {}; -- Realm -> its draw for a place among the candidates (equal cardinals, favour and regions), kept until the next election.

-- Test logging. Writes MK1212_conclave_log.txt in the Attila folder, including a yearly summary of the College and every step of the College
-- and Conclave panels. Set to false before release.
CONCLAVE_LOG_ENABLED = false;
-- Test only: the player starts with at least CONCLAVE_DEBUG_PLAYER_CARDINALS cardinals (taken from the Curia; topped up again when the See falls
-- vacant), and the See falls vacant on the player's turn CONCLAVE_DEBUG_TURN (first ballot the turn after). AI realms try to win cardinals
-- four times as often, but not the player's until the test election is over.
CONCLAVE_DEBUG = false;
CONCLAVE_DEBUG_TURN = 2;
CONCLAVE_DEBUG_PLAYER_CARDINALS = 3;
-- Test only: CONCLAVE_DEBUG_FORCE_VACANCY deadlocks the test election's first ballot (to see a vacancy; the test build leaves it off).
-- CONCLAVE_DEBUG_HUMAN_WINS: the player's candidate wins the test election whatever the vote. Each is used once.
CONCLAVE_DEBUG_FORCE_VACANCY = false;
CONCLAVE_DEBUG_HUMAN_WINS = false;
-- Test only: crusades come fast, to try Call a Crusade after the Fifth and the Pope's own Sixth: the Fifth is announced on turn
-- CONCLAVE_DEBUG_FIFTH_CRUSADE[1] and begins on [2], every crusade lasts CONCLAVE_DEBUG_CRUSADE_TURNS, the Pope's next crusade after the
-- Fifth comes CONCLAVE_DEBUG_CRUSADE_GAP turns after it ends (the usual interval after that, so the next one is the player's), and the Pope
-- can be asked CONCLAVE_DEBUG_CRUSADE_WAIT turns after a crusade ends.
CONCLAVE_DEBUG_FAST_CRUSADES = false;
CONCLAVE_DEBUG_FIFTH_CRUSADE = {4, 5};
CONCLAVE_DEBUG_CRUSADE_TURNS = 2;
CONCLAVE_DEBUG_CRUSADE_GAP = {1, 2};
CONCLAVE_DEBUG_CRUSADE_WAIT = 1;
-- Test only: CONCLAVE_DEBUG_RIVAL_PRIEST_FACTION has a priest-cardinal from the start, to try Force Him Out on him early. Realms have
-- no priests at the start, so its ruler stands in for one (any character of the realm will do); he is timid and can be approached at once.
CONCLAVE_DEBUG_RIVAL_PRIEST = false;
CONCLAVE_DEBUG_RIVAL_PRIEST_FACTION = "mk_fact_bologna";
CONCLAVE_DEBUG_RIVAL_PRIEST_SEATED = false; -- Saved: he is seated once, not again after he leaves.
-- Test only: a human Catholic player at war with another Catholic realm gets the Pope's Cease Hostilities mission once from turn 4,
-- only when neither realm is excommunicated (Check_Papal_Peace_Mission_Pope, mechanics_pope_favour.lua).
CONCLAVE_DEBUG_PAPAL_PEACE = false;
CONCLAVE_DEBUG_STAGE = 0; -- 0: test election next, 1: done.
CONCLAVE_LAST_CENSUS_TURN = -100;

function Log_Conclave(text)
	if not CONCLAVE_LOG_ENABLED then
		return;
	end

	local logfile = io.open("MK1212_conclave_log.txt", "a");

	if logfile then
		logfile:write("[turn "..tostring(cm:model():turn_number()).."] "..text.."\n");
		logfile:close();
	end
end


-- Shows an event message to the realm if a player runs it (the AI gets none). primary may be a text key or a name.
function Message_Pope_College(faction_name, title, primary, secondary, image)
	local faction = cm:model():world():faction_by_key(faction_name);

	if faction and faction:is_human() then
		cm:show_message_event(faction_name, title, primary, secondary, true, image);
	end
end

-- Old saves (2026-11-15): a human player may still carry a priest bundle (PLAYER_PRIEST_BUNDLE) from before players and the AI had the same
-- agent caps. It comes off at once and again at each of his turn starts, in multiplayer too (only the player's own realm is touched).
function Add_Player_Priest_Listeners_Pope_College()
	cm:add_listener(
		"FactionTurnStart_Player_Priests_Pope_College",
		"FactionTurnStart",
		function(context) return context:faction():is_human() end,
		function(context) Remove_Player_Priest_Bundles_Pope_College(context:faction()) end,
		true
	);

	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);

		if faction:is_human() then
			Remove_Player_Priest_Bundles_Pope_College(faction);
		end
	end
end

function Add_Pope_College_Listeners()
	cm:add_listener(
		"FactionTurnStart_Pope_College",
		"FactionTurnStart",
		true,
		function(context) FactionTurnStart_Pope_College(context) end,
		true
	);
	cm:add_listener(
		"FactionTurnEnd_Pope_College",
		"FactionTurnEnd",
		true,
		function(context) FactionTurnEnd_Pope_College(context) end,
		true
	);
	cm:add_listener(
		"DilemmaChoiceMadeEvent_Pope_College",
		"DilemmaChoiceMadeEvent",
		true,
		function(context) DilemmaChoiceMadeEvent_Pope_College(context) end,
		true
	);

	if cm:is_multiplayer() and MP_Send_Register then
		MP_Send_Register("college_approach", College_Approach_MP_Click);
		MP_Send_Register("college_pope", College_Pope_MP_Click);
		MP_Send_Register("college_assassinate", College_Assassinate_MP_Click);
		MP_Send_Register("college_crusade", College_Crusade_MP_Click);
		MP_Send_Register("conclave_vote", Conclave_Vote_MP_Pope_College);
	end

	-- The College of 1212. Also replaces the College of saves from before the roster.
	if COLLEGE_OF_CARDINALS_ROSTER_SEEDED == false then
		Seed_Roster_Pope_College();
	end

	if CONCLAVE_DEBUG then
		Debug_Start_Pope_College();
	end

	if next(POPE_REGNAL_COUNT) == nil then
		Init_Regnal_Count_Pope_College();
	end

	Log_Conclave("College loaded: "..tostring(Count_Cardinals_Pope_College()).." cardinals, last appointment turn "..tostring(COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN));
end

function FactionTurnStart_Pope_College(context)
	local faction = context:faction();
	local faction_name = faction:name();
	local turn_number = cm:model():turn_number();

	-- On the Pope's turn: deaths, once a year the new cardinals and the realms' attempts to win cardinals, and every few turns the Curia's.
	-- With the See vacant no cardinals are named.
	if PAPAL_FAVOUR_SYSTEM_ACTIVE and faction_name == PAPAL_STATES_KEY then
		Prune_Pope_College();

		if turn_number - COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN >= Pope_Turns_Per_Year() then
			COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN = turn_number;

			if not Is_Sede_Vacante_Pope_College() then
				-- A free seat goes to a waiting protege, then to the realms' priests, and only then to the Pope's own man.
				local protege_seated = Protege_Can_Sit_Pope_College();

				if protege_seated then
					Create_Cardinal_Pope_College(false);
				end

				Elevate_Priests_Pope_College();

				if not protege_seated and Count_Cardinals_Pope_College() < COLLEGE_OF_CARDINALS_SIZE then
					Create_Cardinal_Pope_College(false);
				end

				Pack_College_Pope_College();
			end

			AI_Influence_Pope_College();
		end

		if turn_number - COLLEGE_OF_CARDINALS_LAST_RECLAIM_TURN >= COLLEGE_OF_CARDINALS_RECLAIM_TURNS then
			COLLEGE_OF_CARDINALS_LAST_RECLAIM_TURN = turn_number;
			Curia_Influence_Pope_College();
		end
	end

	-- A player pays its cardinals' pensions. AI realms don't, but their turns still clear the College of the dead.
	if PAPAL_FAVOUR_SYSTEM_ACTIVE and faction_name ~= PAPAL_STATES_KEY and faction:state_religion() == "att_rel_chr_catholic" then
		Pay_Pensions_Pope_College(faction);
	end

	Update_Friends_Bundle_Pope_College(faction_name);

	if faction:is_human() then
		Pope_Button_Check();
		Log_Census_Pope_College();
		Expire_Goodwill_Pope_College(faction);

		if CONCLAVE_DEBUG and CONCLAVE_DEBUG_STAGE < 1 and PAPAL_FAVOUR_SYSTEM_ACTIVE and turn_number >= CONCLAVE_DEBUG_TURN then
			Debug_Conclave_Pope_College(faction);
		elseif cm:is_multiplayer() == false and PAPAL_FAVOUR_SYSTEM_ACTIVE and CONCLAVE_VACANCY_TURN > 0 and CONCLAVE_PENDING_NAME == ""
			and turn_number > CONCLAVE_LAST_BALLOT_TURN and not Rome_Dilemma_Pending_Pope() then
			-- The See is vacant: the College holds its first ballot, or votes again (not while Rome's conqueror decides its fate).
			Log_Conclave("The See has been vacant since turn "..tostring(CONCLAVE_VACANCY_TURN)..": "..(CONCLAVE_BALLOTS == 0 and "the College holds its first ballot." or "the College votes again."));
			Begin_Conclave_Pope_College(CONCLAVE_VACANCY_NAME, CONCLAVE_VACANCY_AGE);
		elseif cm:is_multiplayer() and PAPAL_FAVOUR_SYSTEM_ACTIVE and CONCLAVE_VACANCY_TURN > 0 and turn_number > CONCLAVE_LAST_BALLOT_TURN
			and not Rome_Dilemma_Pending_Pope() then
			Begin_Conclave_MP_Pope_College();
		end

		if cm:is_multiplayer() and PAPAL_FAVOUR_SYSTEM_ACTIVE and CONCLAVE_VACANCY_TURN > 0 then
			Roll_Conclave_Ties_Pope_College();
		end

		if cm:is_multiplayer() and PAPAL_FAVOUR_SYSTEM_ACTIVE and CONCLAVE_VACANCY_TURN > 0 and COLLEGE_VOTE_OFFERED_MP[faction_name] ~= CONCLAVE_VACANCY_TURN then
			COLLEGE_VOTE_OFFERED_MP[faction_name] = CONCLAVE_VACANCY_TURN;
			Offer_Votes_Pope_College(faction_name);
		end
	end
end

-- No Pope: an election is waiting for the player's vote, or no candidate has won two-thirds yet.
function Is_Sede_Vacante_Pope_College()
	return CONCLAVE_VACANCY_TURN > 0 or CONCLAVE_PENDING_NAME ~= "" or POPE_ASSASSINATION_SUCCESSION ~= "";
end

-- The election is over without a vote: a Pope was put on the throne by the sword, or deposed with the papacy (mechanics_pope_favour.lua).
function End_Sede_Vacante_Pope_College()
	if not Is_Sede_Vacante_Pope_College() then
		return;
	end

	if CONCLAVE_PENDING_NAME ~= "" then
		Remove_Conclave_Panel_Pope_UI();
	end

	CONCLAVE_PENDING_NAME = "";
	CONCLAVE_PENDING_AGE = 0;
	POPE_ASSASSINATION_SUCCESSION = "";
	CONCLAVE_VACANCY_TURN = 0;
	CONCLAVE_VACANCY_NAME = "";
	CONCLAVE_VACANCY_AGE = 0;
	CONCLAVE_BALLOTS = 0;
	CONCLAVE_ACCESSION = {};
	CONCLAVE_STRAY = {};
	CONCLAVE_TIE_ROLL = {};
	COLLEGE_VOTE_PLEDGE = {};
	COLLEGE_VOTE_PLEDGE_BUYER = {};
	CONCLAVE_MP_VOTES = {};
	Log_Conclave("The vacancy ends without an election.");
end

-- Rome has fallen while the College was voting: a ballot waiting for the player's vote is called off (the See stays vacant) and none is
-- held until the Rome dilemma is answered (Rome_Dilemma_Pending_Pope).
function Suspend_Ballot_Pope_College()
	if CONCLAVE_PENDING_NAME == "" then
		return;
	end

	CONCLAVE_PENDING_NAME = "";
	CONCLAVE_PENDING_AGE = 0;
	Remove_Conclave_Panel_Pope_UI();
	Log_Conclave("Rome has fallen: the ballot waiting for the player's vote is called off.");
end

function FactionTurnEnd_Pope_College(context)
	-- Safety net: an election still waiting for the player's vote (e.g. the panel failed to show) is settled without it.
	if context:faction():is_human() and CONCLAVE_PENDING_NAME ~= "" then
		Log_Conclave("Turn ended with the election still waiting for the player: his cardinals vote for his candidate.");
		Resolve_Pending_Conclave_Pope_College(nil);
		Remove_Conclave_Panel_Pope_UI();
	end
end

---------------------------------------------------------------------------- Roster

-- Readable name for a names_name key (the Popes of POPE_LIST, priests' forenames).
function Name_Pope_College(name_key)
	if NAMES_TO_LOCALISATION and NAMES_TO_LOCALISATION[name_key] then
		return NAMES_TO_LOCALISATION[name_key];
	end

	return tostring(name_key);
end

function Get_Faction_Favour_Pope_College(faction_name)
	return FACTION_POPE_FAVOUR[faction_name] or 5;
end

-- "Cardinal-bishop", "Cardinal-priest", "Cardinal-deacon".
function Get_Order_Text_Pope_College(cardinal)
	return "Cardinal-"..cardinal.order;
end

-- "Cardinal-priest of S. Sabina", or just the order when he holds no title.
function Get_Title_Text_Pope_College(cardinal)
	if cardinal.title and cardinal.title ~= "" then
		return Get_Order_Text_Pope_College(cardinal).." of "..cardinal.title;
	end

	return Get_Order_Text_Pope_College(cardinal);
end

function Count_Cardinals_Pope_College()
	local count = 0;

	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		count = count + 1;
	end

	return count;
end

-- pairs order is per machine
function Sorted_Keys_Pope_College(tab)
	local keys = {};

	for k, v in pairs(tab) do
		table.insert(keys, k);
	end

	table.sort(keys, function(a, b)
		local id_a = tonumber(string.match(a, "^card_(%d+)$"));
		local id_b = tonumber(string.match(b, "^card_(%d+)$"));

		if id_a and id_b then
			return id_a < id_b;
		end

		return a < b;
	end);

	return keys;
end

-- A cardinal who is a priest of a faction: his character, or nil if he's dead or his faction left the Church.
function Get_Cardinal_Character_Pope_College(cardinal)
	if not cardinal.cqi or cardinal.cqi == "" then
		return nil;
	end

	local character = cm:model():character_for_command_queue_index(tonumber(cardinal.cqi));

	if character == nil or character:is_null_interface() or character:faction():state_religion() ~= "att_rel_chr_catholic" then
		return nil;
	end

	return character;
end

function Get_Cardinal_Age_Pope_College(cardinal)
	local character = Get_Cardinal_Character_Pope_College(cardinal);

	if character then
		return character:age();
	end

	return cardinal.age + math.floor((cm:model():turn_number() - cardinal.appointed) / Pope_Turns_Per_Year());
end

function Is_Title_Free_Pope_College(order, title)
	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		if v.order == order and v.title == title then
			return false;
		end
	end

	return true;
end

-- A free title of the order: the first free one after a random start, or "" if all are held.
function Get_Free_Title_Pope_College(order)
	local titles = COLLEGE_OF_CARDINALS_TITLES[order];
	local start = cm:random_number(#titles);

	for i = 0, #titles - 1 do
		local title = titles[((start - 1 + i) % #titles) + 1];

		if Is_Title_Free_Pope_College(order, title) then
			return title;
		end
	end

	return "";
end

function Add_Cardinal_Pope_College(cardinal)
	local id = "card_"..tostring(COLLEGE_OF_CARDINALS_NEXT_ID);

	COLLEGE_OF_CARDINALS_NEXT_ID = COLLEGE_OF_CARDINALS_NEXT_ID + 1;
	cardinal.cqi = cardinal.cqi or "";
	cardinal.pope = cardinal.pope or 0;
	cardinal.approached = cardinal.approached or -100;
	cardinal.hostile = cardinal.hostile or "";
	cardinal.support = cardinal.support or PAPAL_STATES_KEY;
	cardinal.coerced = cardinal.coerced or false;
	COLLEGE_OF_CARDINALS[id] = cardinal;
	Update_Friends_Bundle_Pope_College(cardinal.support);

	return id;
end

-- Faction key -> number of cardinals supporting it (the Curia's aren't counted).
function Count_Supporters_Pope_College()
	local counts = {};

	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		if v.support ~= PAPAL_STATES_KEY then
			counts[v.support] = (counts[v.support] or 0) + 1;
		end
	end

	return counts;
end

function Count_Faction_Supporters_Pope_College(faction_name)
	return Count_Supporters_Pope_College()[faction_name] or 0;
end

-- The cardinals of the Curia itself.
function Count_Curia_Pope_College()
	local count = 0;

	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		if v.support == PAPAL_STATES_KEY then
			count = count + 1;
		end
	end

	return count;
end

-- A cardinal now supports a realm, or the Curia (PAPAL_STATES_KEY). Whatever bound him before (coercion, going over to a front-runner in a
-- vacancy) no longer holds, and both realms' Friends at the Curia bundles are updated.
function Set_Support_Pope_College(id, faction_name)
	local cardinal = COLLEGE_OF_CARDINALS[id];

	if not cardinal then
		return;
	end

	local previous = cardinal.support;

	cardinal.support = faction_name;
	cardinal.coerced = false;
	cardinal.coerced_until = nil;
	CONCLAVE_ACCESSION[id] = nil;
	CONCLAVE_STRAY[id] = nil;
	Update_Friends_Bundle_Pope_College(previous);
	Update_Friends_Bundle_Pope_College(faction_name);
end

-- A priest's second Papal Favour purchase wins one existing cardinal. Prefer an
-- ordinary Curia supporter; otherwise win an ordinary rival supporter. A realm's
-- own priest-cardinals and the reserved historical papal candidates stay bound.
function Get_Priest_Cardinal_Target_Pope_College(faction_name)
	local members = Get_Members_Pope_College(); -- Prunes deaths before choosing.
	local rival = nil;
	for i = 1, #members do
		local member = members[i];
		local cardinal = COLLEGE_OF_CARDINALS[member.key];
		if cardinal and cardinal.cqi == "" and cardinal.pope == 0 and cardinal.support ~= faction_name then
			if cardinal.support == PAPAL_STATES_KEY then return member.key; end
			if not rival then rival = member.key; end
		end
	end
	return rival;
end

function Award_Priest_Cardinal_Support_Pope_College(faction_name, id)
	local cardinal = COLLEGE_OF_CARDINALS[id];
	local previous = cardinal.support;
	Set_Support_Pope_College(id, faction_name);
	cardinal.approached = cm:model():turn_number();
	if cardinal.hostile == faction_name then cardinal.hostile = ""; end
	if previous ~= PAPAL_STATES_KEY and previous ~= faction_name then
		Message_Lost_Cardinal_Pope_College(previous, "lost");
	end
	Message_Pope_College(faction_name, "message_event_text_text_mk_event_priest_cardinal_support_title",
		"message_event_text_text_mk_event_priest_cardinal_support_primary",
		"message_event_text_text_mk_event_priest_cardinal_support_secondary", 701);
	Log_Conclave("PRIEST PAPAL FAVOUR: "..faction_name.." wins cardinal "..cardinal.name.." ("..id..") from "..previous..".");
end

-- Friends at the Curia: tier 1 for one cardinal, 2 for two or three, 3 for four or more.
function Update_Friends_Bundle_Pope_College(faction_name)
	if not faction_name or faction_name == PAPAL_STATES_KEY or FactionIsAlive(faction_name) ~= true then
		return;
	end

	local count = Count_Faction_Supporters_Pope_College(faction_name);
	local tier = 0;

	if count >= 4 then
		tier = 3;
	elseif count >= 2 then
		tier = 2;
	elseif count >= 1 then
		tier = 1;
	end

	for i = 1, 3 do
		if i ~= tier then
			cm:remove_effect_bundle(COLLEGE_OF_CARDINALS_FRIENDS_BUNDLE..tostring(i), faction_name);
		end
	end

	if tier > 0 then
		cm:apply_effect_bundle(COLLEGE_OF_CARDINALS_FRIENDS_BUNDLE..tostring(tier), faction_name, 0);
	end
end

function Seed_Roster_Pope_College()
	local turn_number = cm:model():turn_number();

	COLLEGE_OF_CARDINALS = {};
	COLLEGE_OF_CARDINALS_NEXT_ID = 1;

	for i = 1, #COLLEGE_OF_CARDINALS_ROSTER_1212 do
		local entry = COLLEGE_OF_CARDINALS_ROSTER_1212[i];
		local nature = entry.nature or COLLEGE_OF_CARDINALS_NATURES[cm:random_number(#COLLEGE_OF_CARDINALS_NATURES)];

		local support = PAPAL_STATES_KEY;

		-- His realm's cause only if it can stand a candidate (the Empire and Portugal start excommunicated).
		if entry.support and FactionIsAlive(entry.support) == true and Can_Field_Party_Pope_College(entry.support) then
			support = entry.support;
		end

		-- One who supports a realm starts his years of loyalty to it (COLLEGE_OF_CARDINALS_LOYAL_YEARS).
		Add_Cardinal_Pope_College({
			name = entry.name, order = entry.order, title = entry.title, home = entry.home, nature = nature, pope = entry.pope or 0,
			age = entry.age + math.floor((turn_number - 1) / Pope_Turns_Per_Year()), appointed = turn_number,
			death_turn = math.max(GetTurnFromYear(entry.died), turn_number + 1), support = support,
			approached = (support ~= PAPAL_STATES_KEY) and turn_number or nil
		});
	end

	COLLEGE_OF_CARDINALS_ROSTER_SEEDED = true;
	COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN = turn_number;
	COLLEGE_OF_CARDINALS_LAST_RECLAIM_TURN = turn_number;
	Log_Conclave("College of 1212 seeded: "..tostring(Count_Cardinals_Pope_College()).." cardinals.");
end

-- A cardinal of a human player's cause has died: he may leave a protege (COLLEGE_OF_CARDINALS_PROTEGE_CHANCE). Not a realm's own priest.
function Note_Protege_Pope_College(cardinal)
	local faction = cm:model():world():faction_by_key(cardinal.support);

	if cardinal.cqi == "" and faction and not faction:is_null_interface() and faction:is_human() and cm:random_number(100) <= COLLEGE_OF_CARDINALS_PROTEGE_CHANCE then
		COLLEGE_OF_CARDINALS_PROTEGES[cardinal.support] = (COLLEGE_OF_CARDINALS_PROTEGES[cardinal.support] or 0) + 1;
		Log_Conclave("Cardinal "..cardinal.name.." leaves a protege for "..cardinal.support..".");
	end
end

-- The realm whose protege the Pope names next, or nil. A protege of a realm that can no longer have cardinals is lost.
function Take_Protege_Pope_College()
	for _, faction_name in ipairs(Sorted_Keys_Pope_College(COLLEGE_OF_CARDINALS_PROTEGES)) do
		local count = COLLEGE_OF_CARDINALS_PROTEGES[faction_name];

		if count > 0 then
			COLLEGE_OF_CARDINALS_PROTEGES[faction_name] = count - 1;

			if Can_Field_Party_Pope_College(faction_name) and FactionIsAlive(faction_name) == true then
				return faction_name;
			end
		end
	end

	return nil;
end

function Remove_Cardinal_Pope_College(id, reason)
	local cardinal = COLLEGE_OF_CARDINALS[id];

	if cardinal then
		if string.sub(reason, 1, 9) == "died aged" then
			Note_Protege_Pope_College(cardinal);
		end

		COLLEGE_OF_CARDINALS[id] = nil;
		CONCLAVE_ACCESSION[id] = nil;
		CONCLAVE_STRAY[id] = nil;
		Update_Friends_Bundle_Pope_College(cardinal.support);
		Log_Conclave("Cardinal "..cardinal.name.." ("..id..") leaves the College: "..reason..".");
	end
end

-- A cardinal leaves the cause of the realm he supports (it was excommunicated, is gone, or he spent his credit pleading for it): one of the
-- realm's own priests leaves the College, as he can't sit for the Curia (his realm may raise him again later); any other returns to the
-- Curia. Returns true if he left the College.
function Release_Cardinal_Pope_College(id, reason)
	local cardinal = COLLEGE_OF_CARDINALS[id];

	if cardinal.cqi ~= "" then
		Remove_Cardinal_Pope_College(id, reason);
		return true;
	end

	Log_Conclave("Cardinal "..cardinal.name.." ("..id..") returns to the Curia: "..reason..".");
	Set_Support_Pope_College(id, PAPAL_STATES_KEY);
	return false;
end

-- Why a priest-cardinal's man can't be found, for the log: his realm left the Church, the cqi finds nobody though his realm still lists him
-- (the lookup fails for a living priest), or he is gone from his realm (died or was killed).
function Get_Priest_Gone_Reason_Pope_College(cardinal)
	local character = cm:model():character_for_command_queue_index(tonumber(cardinal.cqi));

	if character and not character:is_null_interface() then
		return "his realm "..character:faction():name().." is no longer Catholic ("..tostring(character:faction():state_religion())..")";
	end

	local faction = cm:model():world():faction_by_key(cardinal.support);

	if faction and not faction:is_null_interface() then
		local character_list = faction:character_list();

		for i = 0, character_list:num_items() - 1 do
			if tostring(character_list:item_at(i):cqi()) == cardinal.cqi then
				return "no character found for cqi "..cardinal.cqi..", yet "..cardinal.support.." still lists him (lookup failed)";
			end
		end
	end

	return "cqi "..cardinal.cqi.." is no longer one of "..cardinal.support.."'s characters (died or killed)";
end

-- Deaths, and realms that can no longer be supported (destroyed, no longer Catholic or excommunicated): their cardinals return to the Curia,
-- their own priests leave the College (Release_Cardinal_Pope_College).
function Prune_Pope_College()
	local turn_number = cm:model():turn_number();

	for _, k in ipairs(Sorted_Keys_Pope_College(COLLEGE_OF_CARDINALS)) do
		local v = COLLEGE_OF_CARDINALS[k];

		if v.cqi ~= "" then
			if not Get_Cardinal_Character_Pope_College(v) then
				-- The reason is only for the log; a failure there mustn't stop the pruning.
				local ok, reason = pcall(Get_Priest_Gone_Reason_Pope_College, v);

				Remove_Cardinal_Pope_College(k, ok and reason or "died, or his realm left the Church");
			elseif v.support == PAPAL_STATES_KEY then
				-- Older saves: a realm's priest sent to the Curia by excommunication or a plea for his realm.
				Remove_Cardinal_Pope_College(k, "a realm's priest sitting for the Curia (older save)");
			end
		elseif turn_number >= v.death_turn then
			Remove_Cardinal_Pope_College(k, "died aged "..tostring(Get_Cardinal_Age_Pope_College(v)));
		end
	end

	for _, k in ipairs(Sorted_Keys_Pope_College(COLLEGE_OF_CARDINALS)) do
		local v = COLLEGE_OF_CARDINALS[k];

		if v.support ~= PAPAL_STATES_KEY then
			local faction = cm:model():world():faction_by_key(v.support);

			if not faction or FactionIsAlive(v.support) ~= true or faction:state_religion() ~= "att_rel_chr_catholic" or FACTION_EXCOMMUNICATED[v.support] == true then
				Release_Cardinal_Pope_College(k, v.support.." is gone, left the Church or is excommunicated");
			end
		end
	end
end

-- Everyone in the College, by order (bishops, priests, deacons), then longest serving:
-- {key, name, order, title, home, support, age, appointed, nature, pope, character (priests only)}.
function Get_Members_Pope_College(read_only)
	local members = {};
	local order_rank = {["bishop"] = 1, ["priest"] = 2, ["deacon"] = 3};
	local turn_number = read_only and cm:model():turn_number();

	if not read_only then
		Prune_Pope_College();
	end

	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		local support = v.support;

		if read_only then
			support = Get_Pruned_Support_Pope_College(v, turn_number);
		end

		if support then
			table.insert(members, {key = k, name = v.name, order = v.order, title = v.title, home = v.home, support = support, age = Get_Cardinal_Age_Pope_College(v),
				appointed = v.appointed, nature = v.nature, pope = v.pope, coerced = v.coerced, character = Get_Cardinal_Character_Pope_College(v)});
		end
	end

	table.sort(members, function(a, b)
		if order_rank[a.order] ~= order_rank[b.order] then
			return order_rank[a.order] < order_rank[b.order];
		elseif a.appointed ~= b.appointed then
			return a.appointed < b.appointed;
		end

		return tonumber(string.sub(a.key, 6)) < tonumber(string.sub(b.key, 6));
	end);

	return members;
end

-- Who the cardinal would support once Prune_Pope_College ran, without running it: nil if he would leave the College.
function Get_Pruned_Support_Pope_College(cardinal, turn_number)
	if cardinal.cqi ~= "" then
		if not Get_Cardinal_Character_Pope_College(cardinal) or cardinal.support == PAPAL_STATES_KEY then
			return nil;
		end
	elseif turn_number >= cardinal.death_turn then
		return nil;
	end

	if cardinal.support ~= PAPAL_STATES_KEY then
		local faction = cm:model():world():faction_by_key(cardinal.support);

		if not faction or FactionIsAlive(cardinal.support) ~= true or faction:state_religion() ~= "att_rel_chr_catholic" or FACTION_EXCOMMUNICATED[cardinal.support] == true then
			return (cardinal.cqi == "") and PAPAL_STATES_KEY or nil;
		end
	end

	return cardinal.support;
end

---------------------------------------------------------------------------- New cardinals

-- The Catholic realm with the best claim to have a churchman named at its request (favour, size, cardinals already supporting it).
function Get_Nominating_Faction_Pope_College()
	local faction_list = cm:model():world():faction_list();
	local supporters = Count_Supporters_Pope_College();
	local best_faction = nil;
	local best_claim = 0;

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);
		local faction_name = current_faction:name();

		if current_faction:state_religion() == "att_rel_chr_catholic" and faction_name ~= PAPAL_STATES_KEY and FACTION_EXCOMMUNICATED[faction_name] ~= true
		and FactionIsAlive(faction_name) == true and Get_Faction_Favour_Pope_College(faction_name) >= COLLEGE_OF_CARDINALS_NOMINEE_MIN_FAVOUR then
			local claim = (Get_Faction_Favour_Pope_College(faction_name) * 2) + math.min(current_faction:region_list():num_items(), 10) - ((supporters[faction_name] or 0) * 6);

			if best_faction == nil or claim > best_claim then
				best_faction = current_faction;
				best_claim = claim;
			end
		end
	end

	return best_faction;
end

-- The faction's highest-level priest of at least min_rank who isn't a cardinal yet.
function Get_Best_Priest_Pope_College(faction, min_rank)
	local character_list = faction:character_list();
	local seated = {};
	local best_priest = nil;

	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		if v.cqi ~= "" then
			seated[v.cqi] = true;
		end
	end

	for i = 0, character_list:num_items() - 1 do
		local character = character_list:item_at(i);

		if character:character_type("dignitary") and character:rank() >= min_rank and not seated[tostring(character:cqi())]
		and not COLLEGE_OF_CARDINALS_UNSEATED[tostring(character:cqi())] then
			if best_priest == nil or character:rank() > best_priest:rank() then
				best_priest = character;
			end
		end
	end

	return best_priest;
end

-- Whether a protege is waiting and a seat is free for him.
function Protege_Can_Sit_Pope_College()
	if Count_Cardinals_Pope_College() >= COLLEGE_OF_CARDINALS_MAX_SIZE then
		return false;
	end

	for faction_name, count in pairs(COLLEGE_OF_CARDINALS_PROTEGES) do
		if count > 0 then
			return true;
		end
	end

	return false;
end

-- The Pope names a new cardinal: a waiting protege first, else mostly a man of the Curia, sometimes a churchman at a realm's request (that realm's
-- priest of level COLLEGE_OF_CARDINALS_MIN_RANK or more if it has one). curia_only: always the Curia's man.
function Create_Cardinal_Pope_College(curia_only)
	local turn_number = cm:model():turn_number();
	local order = "priest";
	local nominating_faction = nil;
	local protege_faction = nil;

	if cm:random_number(2) == 1 then
		order = "deacon";
	end

	if not curia_only then
		protege_faction = Take_Protege_Pope_College();
	end

	if not curia_only and not protege_faction and cm:random_number(100) <= COLLEGE_OF_CARDINALS_NOMINEE_CHANCE then
		nominating_faction = Get_Nominating_Faction_Pope_College();
	end

	local age = cm:random_number(COLLEGE_OF_CARDINALS_NEW_MAX_AGE, COLLEGE_OF_CARDINALS_NEW_MIN_AGE);
	local years = cm:random_number(COLLEGE_OF_CARDINALS_NEW_MAX_YEARS, COLLEGE_OF_CARDINALS_NEW_MIN_YEARS);
	local cardinal = {
		name = COLLEGE_OF_CARDINALS_NEW_NAMES[cm:random_number(#COLLEGE_OF_CARDINALS_NEW_NAMES)],
		order = order, title = Get_Free_Title_Pope_College(order), age = age, appointed = turn_number, death_turn = turn_number + (years * Pope_Turns_Per_Year()),
		nature = COLLEGE_OF_CARDINALS_NATURES[cm:random_number(#COLLEGE_OF_CARDINALS_NATURES)], support = protege_faction or PAPAL_STATES_KEY,
		home = COLLEGE_OF_CARDINALS_ITALIAN_HOMES[cm:random_number(#COLLEGE_OF_CARDINALS_ITALIAN_HOMES)]
	};

	if nominating_faction then
		local faction_name = nominating_faction:name();
		local priest = Get_Best_Priest_Pope_College(nominating_faction, COLLEGE_OF_CARDINALS_MIN_RANK);

		cardinal.support = faction_name;
		cardinal.home = nominating_faction:home_region():name();

		if priest then
			cardinal.name = Name_Pope_College(priest:get_forename());
			cardinal.cqi = tostring(priest:cqi());
			cardinal.age = priest:age();
		end
	end

	local id = Add_Cardinal_Pope_College(cardinal);

	Log_Conclave("New cardinal "..cardinal.name.." ("..id..", "..Get_Title_Text_Pope_College(cardinal)..", "..cardinal.nature..", home "..cardinal.home..") supports "..cardinal.support..".");

	if cardinal.support ~= PAPAL_STATES_KEY then
		if cardinal.cqi ~= "" then
			Message_Pope_College(cardinal.support, "message_event_text_text_mk_event_college_of_cardinals_cardinal_added_title",
				Get_Cardinal_Character_Pope_College(cardinal):get_forename(), "message_event_text_text_mk_event_college_of_cardinals_cardinal_added_secondary", 701);
		else
			Message_Pope_College(cardinal.support, "message_event_text_text_mk_event_college_of_cardinals_cardinal_added_title",
				"message_event_text_text_mk_event_college_of_cardinals_crown_added_primary",
				"message_event_text_text_mk_event_college_of_cardinals_crown_added_secondary", 701);
		end
	end

	return id;
end

-- The chance this year that a realm's priest of level COLLEGE_OF_CARDINALS_MIN_RANK or more is raised to the College.
function Get_Priest_Elevation_Chance_Pope_College(priest)
	local favour_bonus = math.max(0, Get_Faction_Favour_Pope_College(priest:faction():name()) - 5) * COLLEGE_OF_CARDINALS_PRIEST_FAVOUR_CHANCE;
	return math.min(90, COLLEGE_OF_CARDINALS_PRIEST_CHANCE + ((priest:rank() - COLLEGE_OF_CARDINALS_MIN_RANK) * COLLEGE_OF_CARDINALS_PRIEST_LEVEL_CHANCE) + favour_bonus);
end

-- How many priest-cardinals the realm may have: by its imperium level (COLLEGE_OF_CARDINALS_PRIEST_MAX_BY_IMPERIUM).
function Get_Priest_Max_Pope_College(faction)
	return COLLEGE_OF_CARDINALS_PRIEST_MAX_BY_IMPERIUM[Get_Imperium_Level_Pope_College(faction)];
end

-- Once a year each Catholic realm's best priest of level COLLEGE_OF_CARDINALS_MIN_RANK or more who isn't a cardinal may be raised to the College
-- (one per realm), while it has fewer priest-cardinals than its imperium allows and the College has a free seat. He supports his own realm for
-- as long as he lives and can't be won away; a player is told. A devout player has more tries (Is_Devout_Pope_College).
function Elevate_Priests_Pope_College()
	local faction_list = cm:model():world():faction_list();
	local priest_cardinals = {};

	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		if v.cqi ~= "" then
			priest_cardinals[v.support] = (priest_cardinals[v.support] or 0) + 1;
		end
	end

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);
		local faction_name = current_faction:name();
		local tried = false;

		if Count_Cardinals_Pope_College() < COLLEGE_OF_CARDINALS_MAX_SIZE and current_faction:state_religion() == "att_rel_chr_catholic" and faction_name ~= PAPAL_STATES_KEY
		and FACTION_EXCOMMUNICATED[faction_name] ~= true and FactionIsAlive(faction_name) == true and (priest_cardinals[faction_name] or 0) < Get_Priest_Max_Pope_College(current_faction) then
			local priest = Get_Best_Priest_Pope_College(current_faction, COLLEGE_OF_CARDINALS_MIN_RANK);

			if priest then
				local chance = Get_Priest_Elevation_Chance_Pope_College(priest);
				local name = Name_Pope_College(priest:get_forename());

				tried = true;

				if cm:random_number(100) <= chance then
					Raise_Priest_Pope_College(current_faction, priest, chance);
				else
					Log_Conclave("Priest "..name.." of "..faction_name.." (level "..tostring(priest:rank())..", "..tostring(chance).."%) is passed over this year.");
				end
			end
		end

		if Is_Devout_Pope_College(current_faction) then
			Raise_Devout_Priests_Pope_College(current_faction, COLLEGE_OF_CARDINALS_DEVOUT_PRIESTS - (tried and 1 or 0));
		end
	end
end

-- Seats a priest in the College for his realm.
function Raise_Priest_Pope_College(faction, priest, chance)
	local faction_name = faction:name();
	local name = Name_Pope_College(priest:get_forename());
	local turn_number = cm:model():turn_number();
	-- A year before another realm can approach him (COLLEGE_OF_CARDINALS_LOYAL_YEARS), as for any cardinal who supports a realm.
	local cardinal = {name = name, order = "priest", title = Get_Free_Title_Pope_College("priest"), age = priest:age(), appointed = turn_number,
		death_turn = turn_number, nature = COLLEGE_OF_CARDINALS_NATURES[cm:random_number(#COLLEGE_OF_CARDINALS_NATURES)], support = faction_name,
		home = faction:home_region():name(), cqi = tostring(priest:cqi()), approached = turn_number};
	local id = Add_Cardinal_Pope_College(cardinal);

	Log_Conclave("Priest "..name.." of "..faction_name.." (level "..tostring(priest:rank())..", "..tostring(chance).."%, cqi "..cardinal.cqi..") is raised to the College ("..
		id..", "..Get_Title_Text_Pope_College(cardinal)..").");

	Message_Pope_College(faction_name, "message_event_text_text_mk_event_college_of_cardinals_cardinal_added_title", priest:get_forename(),
		"message_event_text_text_mk_event_college_of_cardinals_cardinal_added_secondary", 701);
end

-- A devout realm: a human player in the Pope's high favour (2026-11-09: the slowest and safest road to the Papacy, priests and favour alone).
function Is_Devout_Pope_College(faction)
	local faction_name = faction:name();

	return faction:is_human() and faction:state_religion() == "att_rel_chr_catholic" and faction_name ~= PAPAL_STATES_KEY and FACTION_EXCOMMUNICATED[faction_name] ~= true
		and FactionIsAlive(faction_name) == true and Get_Faction_Favour_Pope_College(faction_name) >= COLLEGE_OF_CARDINALS_DEVOUT_FAVOUR;
end

-- A full College makes room for a devout realm's priest: its longest-serving man of the Curia retires, but never one of the men history made Pope.
-- Returns true if a seat was freed.
function Retire_Curia_Cardinal_Pope_College()
	local oldest, oldest_turn = nil, nil;

	for _, k in ipairs(Sorted_Keys_Pope_College(COLLEGE_OF_CARDINALS)) do
		local v = COLLEGE_OF_CARDINALS[k];

		if v.support == PAPAL_STATES_KEY and v.cqi == "" and v.pope == 0 and (oldest == nil or v.appointed < oldest_turn) then
			oldest, oldest_turn = k, v.appointed;
		end
	end

	if not oldest then
		return false;
	end

	Remove_Cardinal_Pope_College(oldest, "retired to make way for a priest of a devout realm");

	return true;
end

-- A devout realm's further tries this year to raise its best priests, up to what its imperium allows.
function Raise_Devout_Priests_Pope_College(faction, tries)
	local faction_name = faction:name();

	for attempt = 1, tries do
		local seated = 0;

		for k, v in pairs(COLLEGE_OF_CARDINALS) do
			if v.cqi ~= "" and v.support == faction_name then
				seated = seated + 1;
			end
		end

		if seated >= Get_Priest_Max_Pope_College(faction) then
			return;
		end

		local priest = Get_Best_Priest_Pope_College(faction, COLLEGE_OF_CARDINALS_MIN_RANK);

		if not priest then
			return;
		end

		local chance = Get_Priest_Elevation_Chance_Pope_College(priest);

		if cm:random_number(100) <= chance then
			if Count_Cardinals_Pope_College() >= COLLEGE_OF_CARDINALS_MAX_SIZE and not Retire_Curia_Cardinal_Pope_College() then
				return;
			end

			Raise_Priest_Pope_College(faction, priest, chance);
		end
	end
end

---------------------------------------------------------------------------- Winning cardinals over

function Faction_Holds_Region_Pope_College(faction, region_name)
	local region = cm:model():world():region_manager():region_by_key(region_name);

	return region ~= nil and not region:is_null_interface() and region:owning_faction():name() == faction:name();
end

function Faction_Has_Leverage_Pope_College(faction, region_name)
	if Faction_Holds_Region_Pope_College(faction, region_name) then
		return true;
	end

	-- An army standing in his home region.
	local force_list = faction:military_force_list();

	for i = 0, force_list:num_items() - 1 do
		local force = force_list:item_at(i);

		if force:has_general() and force:general_character():has_region() and force:general_character():region():name() == region_name then
			return true;
		end
	end

	return false;
end

-- How many approaches a realm's envoy can make in a turn with gifts or to force a man out: one, or two for a human player of high imperium
-- (2026-11-09: so that great wealth can buy a faster takeover).
function Get_Approach_Limit_Pope_College(faction)
	if faction:is_human() and Get_Imperium_Level_Pope_College(faction) >= COLLEGE_OF_CARDINALS_EXTRA_APPROACH_IMPERIUM then
		return 2;
	end

	return 1;
end

-- Whether a realm has used up this kind of approach this turn. Apply Pressure has one of its own, apart from the envoy's.
function Approach_Used_Pope_College(faction, kind)
	local faction_name = faction:name();
	local turn_number = cm:model():turn_number();

	if kind == "pressure" then
		return COLLEGE_OF_CARDINALS_PRESSURE_TURN[faction_name] == turn_number;
	end

	return COLLEGE_OF_CARDINALS_ENVOY[faction_name] == turn_number and (COLLEGE_OF_CARDINALS_ENVOY_COUNT[faction_name] or 1) >= Get_Approach_Limit_Pope_College(faction);
end

-- A cardinal's pension each turn.
function Get_Pension_Pope_College()
	return math.floor(COLLEGE_OF_CARDINALS_PENSION / Pope_Turns_Per_Year());
end

-- How much harder the realm's size makes it to win its cardinals away (COLLEGE_OF_CARDINALS_REGION_HOLD), in percent.
function Get_Realm_Hold_Pope_College(faction_name)
	local faction = cm:model():world():faction_by_key(faction_name);

	if faction_name == PAPAL_STATES_KEY or not faction or faction:is_null_interface() then
		return 0;
	end

	local hold = math.min(COLLEGE_OF_CARDINALS_REGION_HOLD_MAX, faction:region_list():num_items() * COLLEGE_OF_CARDINALS_REGION_HOLD);

	if faction:is_human() then
		hold = hold + COLLEGE_OF_CARDINALS_PLAYER_HOLD;
	end

	return hold;
end

-- Whether a faction can approach a cardinal with "gifts" or "pressure" (to win his support) or "unseat" (pressure to make him give up his seat),
-- and how likely it is to work. Every cardinal the realm already has makes the next one dearer and, once the Curia is down to a third of the
-- College (COLLEGE_OF_CARDINALS_CURIA_SHARE), less likely. Its envoy approaches one cardinal a turn.
-- Another realm's own priest can't be won over, only unseated. Any cardinal but ours and the Curia's candidate can be unseated: the pressure
-- chance of his nature, less the regions of the realm he supports (COLLEGE_OF_CARDINALS_REGION_HOLD), not the rival penalty nor the cardinals
-- the realm already has; it needs no leverage, and has at most COLLEGE_OF_CARDINALS_UNSEAT_MAX_CHANCE. A freed seat lets the Pope name a new man
-- and the realms' priests be raised.
-- Returns {allowed, reason (COLLEGE_UI_TEXT key when not allowed), chance, cost, leverage, pension, hold (Get_Realm_Hold_Pope_College of the realm
-- he supports, taken off the chance), unseat}.
function Get_Approach_Pope_College(faction_name, id, kind)
	local cardinal = COLLEGE_OF_CARDINALS[id];
	local faction = cm:model():world():faction_by_key(faction_name);
	local status = {allowed = false, reason = nil, chance = 0, cost = 0, leverage = false, pension = Get_Pension_Pope_College(), hold = 0, unseat = false};

	if not cardinal then
		status.reason = "approach_none";
		return status;
	end

	local held = Count_Faction_Supporters_Pope_College(faction_name);

	status.unseat = (kind == "unseat");

	if status.unseat then
		held = 0;
	end

	status.cost = math.floor((COLLEGE_OF_CARDINALS_GIFT_COST[cardinal.order] or 4000) * (100 + (held * COLLEGE_OF_CARDINALS_HELD_COST)) / 100);

	if kind == "gifts" then
		status.chance = COLLEGE_OF_CARDINALS_GIFT_CHANCE[cardinal.nature] + ((Get_Faction_Favour_Pope_College(faction_name) - 5) * COLLEGE_OF_CARDINALS_FAVOUR_CHANCE);
	else
		status.chance = COLLEGE_OF_CARDINALS_PRESSURE_CHANCE[cardinal.nature];
		status.leverage = Faction_Has_Leverage_Pope_College(faction, cardinal.home);

		if kind == "pressure" and status.leverage then
			status.chance = status.chance + COLLEGE_OF_CARDINALS_PRESSURE_LEVERAGE_BONUS;
		end
	end

	if cardinal.support ~= PAPAL_STATES_KEY and cardinal.support ~= faction_name then
		status.hold = Get_Realm_Hold_Pope_College(cardinal.support);
		status.chance = status.chance - status.hold;

		-- Turning him to our cause is harder than driving him from the College.
		if not status.unseat then
			status.chance = status.chance - COLLEGE_OF_CARDINALS_RIVAL_PENALTY;
		end
	end

	if Count_Curia_Pope_College() * COLLEGE_OF_CARDINALS_CURIA_SHARE <= Count_Cardinals_Pope_College() then
		status.chance = status.chance - (held * COLLEGE_OF_CARDINALS_HELD_CHANCE);
	end

	local min_chance = COLLEGE_OF_CARDINALS_MIN_CHANCE;

	if kind ~= "gifts" and Faction_Holds_Region_Pope_College(faction, cardinal.home) then
		min_chance = COLLEGE_OF_CARDINALS_PRESSURE_HOME_MIN_CHANCE;
	end

	status.chance = math.max(min_chance, math.min(status.unseat and COLLEGE_OF_CARDINALS_UNSEAT_MAX_CHANCE or 95, status.chance));

	if cardinal.support == faction_name then
		status.reason = "approach_already";
	elseif cardinal.pope > 0 then
		status.reason = "approach_curia_man";
	elseif cardinal.cqi ~= "" and not status.unseat then
		status.reason = "approach_priest";
	elseif cardinal.hostile == faction_name then
		status.reason = "approach_hostile";
	elseif faction:state_religion() ~= "att_rel_chr_catholic" or FACTION_EXCOMMUNICATED[faction_name] == true then
		status.reason = "approach_excommunicated";
	elseif Approach_Used_Pope_College(faction, kind) then
		status.reason = (kind == "pressure") and "approach_pressure_used" or "approach_envoy";
	elseif cardinal.support ~= PAPAL_STATES_KEY and cm:model():turn_number() - cardinal.approached < COLLEGE_OF_CARDINALS_LOYAL_YEARS * Pope_Turns_Per_Year() then
		status.reason = "approach_loyal";
	elseif cm:model():turn_number() - cardinal.approached < Pope_Turns_Per_Year() then
		status.reason = "approach_recent";
	elseif kind == "gifts" and faction:treasury() < status.cost then
		status.reason = "approach_gold";
	elseif kind == "pressure" and not status.leverage then
		status.reason = "approach_leverage";
	else
		status.allowed = true;
	end

	return status;
end

-- Takes gold from a realm's treasury at once. cm:treasury_mod can't do it with a negative amount: the engine ignores any amount of 0 or less
-- (read from the game's binaries, 2026-11-09). But the treasury is a 32-bit whole number that wraps round, so adding positive amounts that total
-- 2^32 - amount leaves it exactly amount lower. The calls run together, so nothing sees the values in between.
-- DON'T simplify the numbers: the game's Lua numbers are 32-bit floats, which only hold about 7 digits exactly, and anything of 2^31 or more
-- is ignored. Every value passed here is one a float holds exactly: three of 2^30, a whole multiple of 65536, and a small remainder.
function Charge_Treasury_Pope_College(faction_name, amount)
	amount = math.floor(amount);

	if amount > 0 then
		local blocks = math.floor(amount / 65536);
		local remainder = amount - (blocks * 65536);

		cm:treasury_mod(faction_name, 1073741824);
		cm:treasury_mod(faction_name, 1073741824);
		cm:treasury_mod(faction_name, 1073741824);
		cm:treasury_mod(faction_name, 65536 * (16383 - blocks));
		cm:treasury_mod(faction_name, 65536 - remainder);
	end
end

-- A faction tries to win a cardinal over, or to make him give up his seat ("unseat"). Returns {success, scandal (gifts reported / any
-- pressure), unseated} or nil if not allowed.
function Approach_Cardinal_Pope_College(faction_name, id, kind)
	local status = Get_Approach_Pope_College(faction_name, id, kind);
	local cardinal = COLLEGE_OF_CARDINALS[id];

	if not status.allowed then
		Log_Conclave(faction_name.." cannot approach "..tostring(cardinal and cardinal.name).." ("..kind.."): "..tostring(status.reason));
		return nil;
	end

	local previous_support = cardinal.support;
	local success = cm:random_number(100) <= status.chance;
	local outcome = {success = success, scandal = false, unseated = (success and status.unseat)};

	local turn_number = cm:model():turn_number();

	cardinal.approached = turn_number;

	if kind == "pressure" then
		COLLEGE_OF_CARDINALS_PRESSURE_TURN[faction_name] = turn_number;
	else
		COLLEGE_OF_CARDINALS_ENVOY_COUNT[faction_name] = (COLLEGE_OF_CARDINALS_ENVOY[faction_name] == turn_number) and ((COLLEGE_OF_CARDINALS_ENVOY_COUNT[faction_name] or 1) + 1) or 1;
		COLLEGE_OF_CARDINALS_ENVOY[faction_name] = turn_number;
	end

	if kind == "gifts" then
		if success then
			-- Only a player pays (2026-11-09). An AI realm must still have the gold to try, but its gifts cost it nothing.
			if cm:model():world():faction_by_key(faction_name):is_human() then
				Charge_Treasury_Pope_College(faction_name, status.cost);
			end
		elseif cardinal.nature == "pious" or cardinal.nature == "stern" then
			-- He denounces the attempt at simony.
			outcome.scandal = true;
			Subtract_Pope_Favour(faction_name, 1, "simony");
		end
	else
		-- Pressure on a cardinal is a scandal even when it works; when he resists he never forgives it.
		outcome.scandal = true;

		if success then
			Subtract_Pope_Favour(faction_name, 1, "coercion");
		else
			cardinal.hostile = faction_name;
			Subtract_Pope_Favour(faction_name, 2, "coercion");
		end
	end

	if outcome.unseated then
		Log_Conclave(faction_name.." pressure on cardinal "..cardinal.name.." ("..id..", "..cardinal.nature..", "..tostring(status.chance).."%): he gives up his seat.");
		Remove_Cardinal_Pope_College(id, "gave up his seat under pressure from "..faction_name);

		if cardinal.cqi ~= "" then
			-- A realm's own priest leaves the College but still serves his realm, which can never raise him again.
			COLLEGE_OF_CARDINALS_UNSEATED[cardinal.cqi] = cm:model():turn_number();
			Message_Lost_Cardinal_Pope_College(previous_support, "unseated");
		elseif previous_support ~= PAPAL_STATES_KEY then
			Message_Lost_Cardinal_Pope_College(previous_support, "driven_out");
		end

		return outcome;
	elseif success then
		Set_Support_Pope_College(id, faction_name);
		-- A cardinal won by pressure may still vote with the Curia (COLLEGE_OF_CARDINALS_COERCED_DESERTION).
		cardinal.coerced = (kind == "pressure");

		-- The realm he supported before is told.
		if previous_support ~= PAPAL_STATES_KEY and previous_support ~= faction_name then
			Message_Lost_Cardinal_Pope_College(previous_support, "lost");
		end
	end

	Log_Conclave(faction_name.." "..kind.." on cardinal "..cardinal.name.." ("..id..", "..cardinal.nature..", "..tostring(status.chance).."%): "..(success and "won over" or "refused")..".");

	return outcome;
end

-- An AI realm's yearly chance to try to win a cardinal: higher with papal favour and with size.
function Get_AI_Attempt_Chance_Pope_College(faction)
	local favour = Get_Faction_Favour_Pope_College(faction:name());
	local regions = faction:region_list():num_items();
	local chance = COLLEGE_OF_CARDINALS_AI_BASE_CHANCE + (math.max(0, favour - 5) * COLLEGE_OF_CARDINALS_AI_FAVOUR_CHANCE)
		+ (math.max(0, regions - COLLEGE_OF_CARDINALS_AI_FREE_REGIONS) * COLLEGE_OF_CARDINALS_AI_REGION_CHANCE);

	return math.min(COLLEGE_OF_CARDINALS_AI_MAX_CHANCE, chance);
end

-- Once a year each Catholic AI realm may try to win one cardinal: the approach with the best chance, gifts to anyone or pressure on a timid
-- cardinal whose home it holds. Excommunicated realms can't (Get_Approach_Pope_College).
function AI_Influence_Pope_College()
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);
		local faction_name = current_faction:name();

		if not current_faction:is_human() and current_faction:state_religion() == "att_rel_chr_catholic" and faction_name ~= PAPAL_STATES_KEY
		and FactionIsAlive(faction_name) == true and FACTION_EXCOMMUNICATED[faction_name] ~= true then
			local chance = Get_AI_Attempt_Chance_Pope_College(current_faction);

			if CONCLAVE_DEBUG then
				chance = math.min(100, chance * 4);
			end

			if cm:random_number(100) <= chance then
				local members = Get_Members_Pope_College();
				local best_id = nil;
				local best_kind = nil;
				local best_chance = -1;

				for j = 1, #members do
					for _, kind in ipairs({"gifts", "pressure"}) do
						if (kind == "gifts" or members[j].nature == "timid") and not Debug_Keeps_Cardinal_Pope_College(members[j].support) then
							local status = Get_Approach_Pope_College(faction_name, members[j].key, kind);

							-- The AI only wins cardinals for itself; it never drives a cardinal from the College ("unseat").
							if status.allowed and status.chance > best_chance then
								best_id = members[j].key;
								best_kind = kind;
								best_chance = status.chance;
							end
						end
					end
				end

				if best_id then
					Approach_Cardinal_Pope_College(faction_name, best_id, best_kind);
				end
			end
		end
	end
end

-- The Curia's chance to win back a cardinal: none while it has more than COLLEGE_OF_CARDINALS_RECLAIM_MAX_CURIA. Returns chance, number of
-- the Curia's cardinals.
function Get_Reclaim_Chance_Pope_College()
	local curia = Count_Curia_Pope_College();

	if curia > COLLEGE_OF_CARDINALS_RECLAIM_MAX_CURIA then
		return 0, curia;
	end

	return COLLEGE_OF_CARDINALS_RECLAIM_CHANCE, curia;
end

-- Every COLLEGE_OF_CARDINALS_RECLAIM_TURNS turns the Curia may try to win back a cardinal from the realm with the least papal favour that has
-- one it can win (never a realm's own priest): the one most loyal to the Church. Popes kept their cardinals with benefices, legations and a
-- share of the Church's income.
function Curia_Influence_Pope_College()
	local chance, curia = Get_Reclaim_Chance_Pope_College();

	if chance <= 0 then
		return;
	end

	local faction_list = cm:model():world():faction_list();
	-- Pruned first: a realm excommunicated earlier this turn (an AI's failed gifts) has no cardinals left to win back.
	local members = Get_Members_Pope_College();
	local winnable = {};
	local realm = nil;
	local realm_favour = 0;

	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		if v.support ~= PAPAL_STATES_KEY and v.cqi == "" and not Debug_Keeps_Cardinal_Pope_College(v.support) then
			winnable[v.support] = true;
		end
	end

	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);
		local faction_name = faction:name();

		if not faction:is_human() and winnable[faction_name] and (realm == nil or Get_Faction_Favour_Pope_College(faction_name) < realm_favour) then
			realm = faction_name;
			realm_favour = Get_Faction_Favour_Pope_College(faction_name);
		end
	end

	if not realm then
		return;
	end

	local target = nil;
	local target_loyalty = 0;

	for i = 1, #members do
		if members[i].support == realm and COLLEGE_OF_CARDINALS[members[i].key].cqi == "" and (COLLEGE_OF_CARDINALS_RECLAIM_TARGET[members[i].nature] or 1) > target_loyalty then
			target = members[i].key;
			target_loyalty = COLLEGE_OF_CARDINALS_RECLAIM_TARGET[members[i].nature] or 1;
		end
	end

	local cardinal = COLLEGE_OF_CARDINALS[target];

	chance = chance - Get_Realm_Hold_Pope_College(realm);

	if cm:random_number(100) <= chance then
		Log_Conclave("The Curia ("..tostring(curia).." cardinals, "..tostring(chance).."%) wins back cardinal "..cardinal.name.." ("..target..") from "..realm.." (favour "..tostring(realm_favour)..").");
		Set_Support_Pope_College(target, PAPAL_STATES_KEY);
		Message_Lost_Cardinal_Pope_College(realm, "reclaimed");
	else
		Log_Conclave("The Curia ("..tostring(curia).." cardinals, "..tostring(chance).."%) fails to win back cardinal "..cardinal.name.." ("..target..") from "..realm..".");
	end
end

-- While a realm holds a third of the College, the Pope names an extra cardinal of the Curia each year (up to COLLEGE_OF_CARDINALS_MAX_SIZE),
-- as Popes reshaped the College with new creations.
function Pack_College_Pope_College()
	local total = Count_Cardinals_Pope_College();
	local counts = Count_Supporters_Pope_College();
	local faction_list = cm:model():world():faction_list();

	if total >= COLLEGE_OF_CARDINALS_MAX_SIZE then
		return;
	end

	for i = 0, faction_list:num_items() - 1 do
		local faction_name = faction_list:item_at(i):name();

		if (counts[faction_name] or 0) * 3 >= total then
			Log_Conclave(faction_name.." holds "..tostring(counts[faction_name]).." of "..tostring(total).." cardinals: the Pope names another man of the Curia.");
			Create_Cardinal_Pope_College(true);
			return;
		end
	end
end

-- Each turn a player pays its cardinals' pensions (its own priests cost nothing), the most senior first. Short of gold, the player loses one
-- follower a turn (2026-11-10): the most junior unpaid cardinal goes back to the Curia. The others stay, unpaid, and no debt is carried
-- over. A Pope who supports the realm draws no pay, so he never leaves for want of it (2026-11-12).
-- AI realms pay none (2026-11-08: a recurring charge unbalances them).
function Pay_Pensions_Pope_College(faction)
	local faction_name = faction:name();
	local pension = Get_Pension_Pope_College();
	local members = Get_Members_Pope_College();
	local treasury = faction:treasury();
	local paid = 0;
	local unpaid = {};

	-- After Get_Members_Pope_College, which prunes the College: every Catholic realm's turn does that, AI or not.
	if not faction:is_human() then
		return;
	end

	for i = 1, #members do
		if members[i].support == faction_name and COLLEGE_OF_CARDINALS[members[i].key].cqi == "" then
			if treasury - paid >= pension then
				paid = paid + pension;
			else
				table.insert(unpaid, members[i].key);
			end
		end
	end

	if paid > 0 then
		Charge_Treasury_Pope_College(faction_name, paid);
	end

	if #unpaid > 0 then
		Log_Conclave(faction_name.." has "..tostring(treasury).." gold and owes "..tostring(paid + (#unpaid * pension)).." in pensions: "..tostring(#unpaid).." go unpaid this turn.");

		-- Members come most senior first, so the last unpaid man is the most junior.
		local junior = unpaid[#unpaid];

		Log_Conclave(faction_name.." cannot pay cardinal "..COLLEGE_OF_CARDINALS[junior].name.."'s pension: he returns to the Curia.");
		Set_Support_Pope_College(junior, PAPAL_STATES_KEY);
		Message_Lost_Cardinal_Pope_College(faction_name, "pension");
	end

	Coerced_Cardinals_Leave_Pope_College(faction_name);
end

-- A cardinal a player won by pressure stays only while the fear lasts (2026-11-09: a follower for the short or medium term). The first turn
-- the player has him, his time is set (so a man coerced before this rule gets one too); when it is up he goes back to the Curia. AI realms keep theirs.
function Coerced_Cardinals_Leave_Pope_College(faction_name)
	local turn_number = cm:model():turn_number();
	local left = false;

	for _, k in ipairs(Sorted_Keys_Pope_College(COLLEGE_OF_CARDINALS)) do
		local v = COLLEGE_OF_CARDINALS[k];

		if v.support == faction_name and v.coerced then
			if not v.coerced_until then
				v.coerced_until = turn_number + (cm:random_number(COLLEGE_OF_CARDINALS_COERCED_MAX_YEARS, COLLEGE_OF_CARDINALS_COERCED_MIN_YEARS) * Pope_Turns_Per_Year());
			elseif turn_number >= v.coerced_until then
				Log_Conclave("Cardinal "..v.name.." ("..k..") was coerced by "..faction_name.." and his time is up: he returns to the Curia.");
				Set_Support_Pope_College(k, PAPAL_STATES_KEY);
				left = true;
			end
		end
	end

	if left then
		Message_Lost_Cardinal_Pope_College(faction_name, "coerced");
	end
end

-- The player's answer to an AI realm's offer of votes (COLLEGE_VOTE_OFFER_DILEMMA_PREFIX..n). The keep-the-Pope dilemma (mk_dilemma_papal_backing)
-- is gone with his cost (2026-11-12): a player whose cardinal is elected simply has his support.
function DilemmaChoiceMadeEvent_Pope_College(context)
	if Is_Vote_Offer_Dilemma_Pope_College(context:dilemma()) then
		Answer_Vote_Offer_Pope_College(context:faction():name(), context:choice());
	end
end

---------------------------------------------------------------------------- Crusades at the Pope's request

-- Factions the player could ask the Pope to call a crusade against: each holds a crusade city and is of a crusade religion or a Catholic
-- realm the Pope has excommunicated, or is an excommunicated Catholic realm with no crusade city (its capital is the target). Returns
-- {faction, region} for each, the city it holds with the highest crusade weight, most important first.
function Get_Crusade_Targets_Pope_College(faction_name)
	local regions = {};
	local listed = {};
	local targets = {};

	for region_name, weight in pairs(CRUSADE_REGIONS) do
		table.insert(regions, {name = region_name, weight = weight});
	end

	table.sort(regions, function(a, b)
		if a.weight ~= b.weight then
			return a.weight > b.weight;
		end

		return a.name < b.name;
	end);

	for i = 1, #regions do
		local region = cm:model():world():region_manager():region_by_key(regions[i].name);

		local owner = nil;

		if region and not region:is_null_interface() then
			owner = region:owning_faction();
		end

		if owner and not owner:is_null_interface() then
			local owner_name = owner:name();
			local religion = owner:state_religion();

			if not listed[owner_name] and owner_name ~= faction_name and owner_name ~= PAPAL_STATES_KEY and owner_name ~= "rebels" and FactionIsAlive(owner_name) == true
			and (HasValue(CRUSADE_TARGET_RELIGIONS, religion) or (religion == "att_rel_chr_catholic" and FACTION_EXCOMMUNICATED[owner_name] == true)) then
				listed[owner_name] = true;
				table.insert(targets, {faction = owner_name, region = regions[i].name});
			end
		end
	end

	-- An excommunicated Catholic realm that holds no crusade city can be a target too (2026-11-23): the crusade is aimed at its capital.
	-- After the crusade cities, largest realm first.
	local others = {};
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);
		local owner_name = faction:name();

		if not listed[owner_name] and owner_name ~= faction_name and owner_name ~= PAPAL_STATES_KEY and owner_name ~= "rebels"
		and FACTION_EXCOMMUNICATED[owner_name] == true and faction:state_religion() == "att_rel_chr_catholic" and FactionIsAlive(owner_name) == true then
			local region_name = Get_Excommunicated_Crusade_Region_Pope_College(faction);

			if region_name then
				listed[owner_name] = true;
				table.insert(others, {faction = owner_name, region = region_name, size = faction:region_list():num_items()});
			end
		end
	end

	table.sort(others, function(a, b)
		if a.size ~= b.size then
			return a.size > b.size;
		end

		return a.faction < b.faction;
	end);

	for i = 1, #others do
		table.insert(targets, {faction = others[i].faction, region = others[i].region});
	end

	return targets;
end

-- The city a crusade against an excommunicated realm without a crusade city is aimed at: its capital, or with none its first region; nil
-- if it holds no region (it can't be a target).
function Get_Excommunicated_Crusade_Region_Pope_College(faction)
	if faction:has_home_region() then
		return faction:home_region():name();
	end

	local regions = faction:region_list();

	if regions:num_items() > 0 then
		return regions:item_at(0):name();
	end

	return nil;
end

-- Whether the player can ask the Pope for a crusade now: never before the game's first crusade (the scripted Fifth) has run, and only
-- POPE_CRUSADE_WAIT_YEARS after the last one ended. Returns {allowed, reason (COLLEGE_UI_TEXT key when not allowed), targets, wait (turns
-- left when the reason is crusade_wait)}.
function Get_Crusade_Request_Pope_College(faction_name)
	local status = {allowed = false, reason = nil, targets = Get_Crusade_Targets_Pope_College(faction_name), wait = 0};

	local wait_turns = POPE_CRUSADE_WAIT_YEARS * Pope_Turns_Per_Year();

	if CONCLAVE_DEBUG and CONCLAVE_DEBUG_FAST_CRUSADES then
		wait_turns = CONCLAVE_DEBUG_CRUSADE_WAIT;
	end

	status.wait = (LAST_CRUSADE_END_TURN or -100) + wait_turns - cm:model():turn_number();

	if POPE_CONTROLLING_FACTION ~= faction_name or POPE_CONTROLLING_FACTION == PAPAL_STATES_KEY then
		status.reason = "crusade_not_backed";
	elseif Is_Sede_Vacante_Pope_College() then
		status.reason = "pope_vacant";
	elseif CRUSADE_ACTIVE == true then
		status.reason = "crusade_active";
	elseif Is_Fifth_Crusade_Aftermath_Pending_Crusades and Is_Fifth_Crusade_Aftermath_Pending_Crusades() then
		-- Preserve the Fifth's Cairo choice / Jerusalem mission until it is resolved.
		status.reason = "crusade_active";
	elseif POPE_CRUSADE_REQUESTED == CURRENT_POPE then
		status.reason = "crusade_requested";
	elseif CURRENT_CRUSADE >= MAX_NUM_OF_CRUSADES then
		status.reason = "crusade_none_left";
	elseif SCRIPTED_CRUSADES_LIST[tostring(CURRENT_CRUSADE + 1)] then
		-- The next crusade is a historical one (the Fifth Crusade) that the Pope is already preparing.
		status.reason = "crusade_scripted";
	elseif status.wait > 0 then
		status.reason = "crusade_wait";
	elseif #status.targets == 0 then
		status.reason = "crusade_no_targets";
	else
		status.allowed = true;
	end

	return status;
end

-- The Pope calls a crusade against the target faction at the player's request: the next crusade of the crusade system, aimed at the target's
-- most important crusade city. Returns true if it began.
function Request_Crusade_Pope_College(faction_name, target_faction_name)
	local status = Get_Crusade_Request_Pope_College(faction_name);

	if not status.allowed then
		Log_Conclave(faction_name.." cannot ask for a crusade: "..tostring(status.reason));
		return false;
	end

	for i = 1, #status.targets do
		if status.targets[i].faction == target_faction_name then
			local region_name = status.targets[i].region;

			POPE_CRUSADE_REQUESTED = CURRENT_POPE;
			CURRENT_CRUSADE = CURRENT_CRUSADE + 1;
			-- A crusade lasts CRUSADE_DURATION turns from NEXT_CRUSADE_START_TURN (the crusade script), so it starts now. When it ends the next
			-- crusade is scheduled afresh.
			NEXT_CRUSADE_START_TURN = cm:model():turn_number();
			Log_Conclave("At "..faction_name.."'s request the Pope calls crusade "..tostring(CURRENT_CRUSADE).." against "..target_faction_name.." ("..region_name..").");
			-- The realm that asked is on the crusade from the start (Begin_Crusade joins it before the other players are asked).
			Begin_Crusade(region_name, cm:model():world():faction_by_key(target_faction_name), faction_name);
			return true;
		end
	end

	Log_Conclave(faction_name.." asked for a crusade against "..tostring(target_faction_name)..", which is not a target.");
	return false;
end

-- The effect bundle for an army that joins the current crusade: against a Catholic (excommunicated) realm, one without the crusade's
-- penalty for fighting Catholics.
function Get_Crusade_Army_Bundle_Pope_College()
	if CURRENT_CRUSADE_TARGET_CATHOLIC then
		return CRUSADE_ARMY_BUNDLE_EXCOMMUNICATED;
	end

	return "mk_bundle_army_crusade";
end

-- An excommunicated realm loses every cardinal (to the Curia; its own priests leave the College), and the Pope's backing (called from the
-- excommunication functions).
function Revoke_Support_Pope_College(faction_name)
	local revoked = 0;

	for _, k in ipairs(Sorted_Keys_Pope_College(COLLEGE_OF_CARDINALS)) do
		local v = COLLEGE_OF_CARDINALS[k];

		if v.support == faction_name then
			Release_Cardinal_Pope_College(k, faction_name.." is excommunicated");
			revoked = revoked + 1;
		end
	end

	if faction_name ~= PAPAL_STATES_KEY and POPE_CONTROLLING_FACTION == faction_name then
		Log_Conclave(faction_name.." is excommunicated: the Pope no longer supports it.");
		Set_Papal_Controller(PAPAL_STATES_KEY);
	end

	if revoked > 0 then
		Log_Conclave(faction_name.." is excommunicated: its "..tostring(revoked).." cardinals return to the Curia or, its own priests, leave the College.");
		Message_Lost_Cardinal_Pope_College(faction_name, "revoked");
	end
end

-- Called when low favour is about to excommunicate a realm: with at least COLLEGE_OF_CARDINALS_INTERCESSION_MIN cardinals they plead for it,
-- once per Pope's reign. The most junior of them (not one of its own priests if it can help it) spends his credit: he returns to the Curia,
-- or, one of its priests, leaves the College. Returns true if they pleaded; the caller keeps the realm at favour 1.
function Intercede_Pope_College(faction_name)
	if not PAPAL_FAVOUR_SYSTEM_ACTIVE or COLLEGE_OF_CARDINALS_INTERCESSION[faction_name] == CURRENT_POPE then
		return false;
	end

	local members = Get_Members_Pope_College();
	local supporters = {};
	local spent = nil;

	for i = 1, #members do
		if members[i].support == faction_name then
			table.insert(supporters, members[i].key);
		end
	end

	if #supporters < COLLEGE_OF_CARDINALS_INTERCESSION_MIN then
		return false;
	end

	for i = #supporters, 1, -1 do
		if spent == nil and COLLEGE_OF_CARDINALS[supporters[i]].cqi == "" then
			spent = supporters[i];
		end
	end

	spent = spent or supporters[#supporters];
	COLLEGE_OF_CARDINALS_INTERCESSION[faction_name] = CURRENT_POPE;
	Log_Conclave(faction_name.."'s cardinals plead against its excommunication; "..COLLEGE_OF_CARDINALS[spent].name.." spends his credit.");
	Release_Cardinal_Pope_College(spent, "he pleaded for "..faction_name);
	Message_Pope_College(faction_name, "message_event_text_text_mk_event_college_of_cardinals_intercession_title",
		"message_event_text_text_mk_event_college_of_cardinals_intercession_primary",
		"message_event_text_text_mk_event_college_of_cardinals_intercession_secondary", 701);

	return true;
end

-- Tells a human player a cardinal (or, for "revoked", all of them) left his cause: reason "lost" (won over by another realm), "reclaimed",
-- "pension" or "revoked".
function Message_Lost_Cardinal_Pope_College(faction_name, reason)
	Message_Pope_College(faction_name, "message_event_text_text_mk_event_college_of_cardinals_cardinal_lost_title",
		"message_event_text_text_mk_event_college_of_cardinals_cardinal_"..reason.."_primary",
		"message_event_text_text_mk_event_college_of_cardinals_cardinal_"..reason.."_secondary", 707);
end

---------------------------------------------------------------------------- The Pope himself

-- Whether a realm can try to bribe ("gifts") or threaten ("pressure") the Pope, and its chance.
-- Returns {allowed, reason (COLLEGE_UI_TEXT key when not allowed), chance, cost, regions, excommunication (percent if a threat fails)}.
function Get_Pope_Approach_Pope_College(faction_name, kind)
	local faction = cm:model():world():faction_by_key(faction_name);
	local status = {allowed = false, reason = nil, chance = 0, cost = 0, regions = faction:region_list():num_items(), excommunication = 0};
	local tried = POPE_BRIBE_TRIED;

	if kind == "gifts" then
		status.chance = POPE_BRIBE_CHANCE;
		status.cost = POPE_BRIBE_COST;
	else
		tried = POPE_THREAT_TRIED;
		status.chance = math.max(POPE_THREAT_MIN_CHANCE, math.min(POPE_THREAT_MAX_CHANCE, status.regions * POPE_THREAT_CHANCE_PER_REGION));
		status.excommunication = 100 - status.chance;
	end

	if Is_Sede_Vacante_Pope_College() then
		status.reason = "pope_vacant";
	elseif POPE_CONTROLLING_FACTION == faction_name then
		status.reason = "pope_ours";
	elseif faction:state_religion() ~= "att_rel_chr_catholic" or FACTION_EXCOMMUNICATED[faction_name] == true then
		status.reason = "approach_excommunicated";
	elseif tried[faction_name] == CURRENT_POPE then
		status.reason = "pope_tried";
	elseif kind == "gifts" and faction:treasury() < status.cost then
		status.reason = "approach_gold";
	else
		status.allowed = true;
	end

	return status;
end

-- A realm tries to bribe or threaten the Pope. A bribe is only paid if he accepts; a refusal costs POPE_BRIBE_FAVOUR_LOSS favour. A threat he
-- defies may get the realm excommunicated. Returns {success, excommunicated} or nil if not allowed.
function Approach_Pope_Pope_College(faction_name, kind)
	local status = Get_Pope_Approach_Pope_College(faction_name, kind);

	if not status.allowed then
		Log_Conclave(faction_name.." cannot approach the Pope ("..kind.."): "..tostring(status.reason));
		return nil;
	end

	local outcome = {success = cm:random_number(100) <= status.chance, excommunicated = false};

	if kind == "gifts" then
		POPE_BRIBE_TRIED[faction_name] = CURRENT_POPE;
	else
		POPE_THREAT_TRIED[faction_name] = CURRENT_POPE;
	end

	Log_Conclave(faction_name.." tries to "..(kind == "gifts" and "bribe" or "threaten").." the Pope ("..tostring(status.chance).."%): "..(outcome.success and "he yields" or "he refuses")..".");

	if outcome.success then
		if kind == "gifts" then
			Charge_Treasury_Pope_College(faction_name, status.cost);
		end

		Pope_Backs_Realm_Pope_College(faction_name, kind);
	elseif kind == "gifts" then
		Subtract_Pope_Favour(faction_name, POPE_BRIBE_FAVOUR_LOSS, "pope_bribe");
	elseif cm:random_number(100) <= status.excommunication then
		Log_Conclave("  The Pope excommunicates "..faction_name.." ("..tostring(status.excommunication).."%).");
		outcome.excommunicated = true;
		Force_Excommunication(faction_name);
	end

	return outcome;
end

-- The realm the Pope has come to support gains POPE_BACKING_FAVOUR_GAIN favour (see Subtract_Pope_Favour for the lock while he does).
function Gain_Backing_Favour_Pope_College(faction_name)
	FACTION_POPE_FAVOUR[faction_name] = math.min((FACTION_POPE_FAVOUR[faction_name] or 5) + POPE_BACKING_FAVOUR_GAIN, MAX_POPE_FAVOUR);
	Update_Pope_Favour(cm:model():world():faction_by_key(faction_name));
end

-- The Pope supports the realm (bribed or threatened) until he dies, as if its cardinal had been elected: the Pope's backing and the favour gain.
function Pope_Backs_Realm_Pope_College(faction_name, kind)
	local previous_controller = Set_Papal_Controller(faction_name);

	Gain_Backing_Favour_Pope_College(faction_name);
	Message_Pope_College(faction_name, "message_event_text_text_mk_event_pope_backing_won_title",
		"message_event_text_text_mk_event_pope_backing_won_primary_"..kind, "message_event_text_text_mk_event_pope_backing_won_secondary", 701);

	if previous_controller ~= PAPAL_STATES_KEY and previous_controller ~= faction_name then
		Message_Pope_College(previous_controller, "message_event_text_text_mk_event_pope_backing_lost_title",
			"message_event_text_text_mk_event_pope_backing_lost_primary", "message_event_text_text_mk_event_pope_backing_lost_secondary", 707);
	end
end

-- A realm that took Rome deposes the Pope and puts a churchman who supports it on the throne (the Rome dilemma's third choice,
-- mechanics_pope_favour.lua). There is no conclave: if the See was vacant the vacancy ends. He takes the next Pope's place in POPE_LIST, as
-- an assassinated Pope's successor does, and supports the realm as a bribed Pope would: the Papal Backing and the favour gain. Returns his
-- name key.
function Install_Pope_Pope_College(faction_name)
	local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);
	local late_pope = (papacy:has_faction_leader() and papacy:faction_leader():get_forename()) or "";
	local curia_name = CONCLAVE_VACANCY_NAME;

	if Is_Sede_Vacante_Pope_College() then
		-- CURRENT_POPE moved on when the See fell vacant. The cardinals' ballots are over.
		if CONCLAVE_PENDING_NAME ~= "" then
			curia_name = CONCLAVE_PENDING_NAME;
		end

		End_Sede_Vacante_Pope_College();
	else
		CURRENT_POPE = CURRENT_POPE + 1;
		curia_name = Get_Roman_Candidate_Pope();
	end

	LAST_POPE = cm:model():turn_number();
	CONCLAVE_LAST_BALLOT_TURN = LAST_POPE;

	-- Like a realm's cardinal elected Pope, he takes neither the late Pope's name nor the one the Curia's candidate would have used.
	local name = Get_Regnal_Name_Pope_College(late_pope, curia_name);
	local age = cm:random_number(POPE_MAX_AGE, POPE_MIN_AGE);
	local previous_controller = Set_Papal_Controller(faction_name);

	Pope_Changeover(name, age, previous_controller, faction_name);
	Gain_Backing_Favour_Pope_College(faction_name);
	Log_Conclave(faction_name.." took Rome and put its own Pope on the throne: "..Name_Pope_College(name).." (age "..tostring(age)..").");

	return name;
end

-- The realm's imperium level (1-7), from the game; 1 if it can't be read. Sets the priest-cardinals it may have and what a failed attempt on the
-- Pope's life costs.
-- The faction's imperium as the DB table fame_levels counts it: 0-7, 0 at the start (vanilla's prologue script takes imperium_level() > 0 as
-- "has levelled up"). 0 if it can't be read.
function Get_Fame_Level_Pope_College(faction)
	local ok, level = pcall(function() return faction:imperium_level(); end);

	if not ok or type(level) ~= "number" then
		return 0;
	end

	return math.max(0, math.min(POPE_MAX_FAME_LEVEL, level));
end

-- The imperium level the game shows: 1-7 (fame levels 6 and 7 both show as 7).
function Get_Imperium_Level_Pope_College(faction)
	return math.min(POPE_IMPERIUM_MAX_LEVEL, Get_Fame_Level_Pope_College(faction) + 1);
end

-- Takes every old priest bundle (PLAYER_PRIEST_BUNDLE, fame levels 0 to POPE_MAX_FAME_LEVEL) off the realm; the game skips one it doesn't
-- carry. Players no longer get one (2026-11-15).
function Remove_Player_Priest_Bundles_Pope_College(faction)
	local faction_name = faction:name();

	for i = 0, POPE_MAX_FAME_LEVEL do
		cm:remove_effect_bundle(PLAYER_PRIEST_BUNDLE..tostring(i), faction_name);
	end
end

-- The faction's assassins (character type "champion") and spies who help it kill the Pope: {assassins, assassins_high, spies, spies_high}.
-- assassins and spies are those of level POPE_ASSASSINATION_AGENT_MIN_LEVEL up to POPE_ASSASSINATION_AGENT_HIGH_LEVEL - 1, the _high ones those
-- of level POPE_ASSASSINATION_AGENT_HIGH_LEVEL or more; lower levels count for nothing. rank() is the level the game shows.
function Count_Assassination_Agents_Pope_College(faction)
	local counts = {assassins = 0, assassins_high = 0, spies = 0, spies_high = 0};
	local character_list = faction:character_list();

	for i = 0, character_list:num_items() - 1 do
		local character = character_list:item_at(i);
		local kind = nil;

		if character:character_type("champion") then
			kind = "assassins";
		elseif character:character_type("spy") then
			kind = "spies";
		end

		if kind then
			local rank = character:rank();

			if rank >= POPE_ASSASSINATION_AGENT_HIGH_LEVEL then
				counts[kind.."_high"] = counts[kind.."_high"] + 1;
			elseif rank >= POPE_ASSASSINATION_AGENT_MIN_LEVEL then
				counts[kind] = counts[kind] + 1;
			end
		end
	end

	return counts;
end

-- Whether a realm can send assassins after the Pope, and what it risks. Returns {allowed, reason (COLLEGE_UI_TEXT key when not allowed),
-- regions, assassins, assassins_high, spies, spies_high (Count_Assassination_Agents_Pope_College), chance, level (imperium), severity
-- ("normal" or "mild"), favour, relations, years, excommunication (percent if it fails; 0 if the realm is excommunicated already)}.
function Get_Pope_Assassination_Pope_College(faction_name)
	local faction = cm:model():world():faction_by_key(faction_name);
	local level = Get_Imperium_Level_Pope_College(faction);
	local severity = (level >= POPE_ASSASSINATION_MILD_LEVEL) and "mild" or "normal";
	local regions = faction:region_list():num_items();
	local agents = Count_Assassination_Agents_Pope_College(faction);
	local chance = math.min(POPE_ASSASSINATION_MAX_CHANCE, (regions * POPE_ASSASSINATION_CHANCE_PER_REGION)
		+ (agents.assassins * POPE_ASSASSINATION_CHANCE_PER_ASSASSIN) + (agents.assassins_high * POPE_ASSASSINATION_CHANCE_PER_HIGH_ASSASSIN)
		+ (agents.spies * POPE_ASSASSINATION_CHANCE_PER_SPY) + (agents.spies_high * POPE_ASSASSINATION_CHANCE_PER_HIGH_SPY));
	local status = {allowed = false, reason = nil, regions = regions, assassins = agents.assassins, assassins_high = agents.assassins_high,
		spies = agents.spies, spies_high = agents.spies_high, chance = chance, level = level, severity = severity,
		favour = POPE_ASSASSINATION_FAVOUR_LOSS, relations = POPE_ASSASSINATION_RELATIONS[severity], years = POPE_ASSASSINATION_BUNDLE_YEARS,
		excommunication = POPE_ASSASSINATION_EXCOMMUNICATION[severity]};

	if FACTION_EXCOMMUNICATED[faction_name] == true then
		status.excommunication = 0;
	end

	if Is_Sede_Vacante_Pope_College() then
		status.reason = "pope_vacant";
	elseif POPE_CONTROLLING_FACTION == faction_name then
		status.reason = "assassinate_ours";
	elseif faction:state_religion() ~= "att_rel_chr_catholic" then
		status.reason = "assassinate_not_catholic";
	elseif POPE_ASSASSINATION_TRIED[faction_name] == CURRENT_POPE then
		status.reason = "pope_tried";
	else
		status.allowed = true;
	end

	return status;
end

-- A realm sends assassins after the Pope. If they succeed he dies and nobody suspects the realm: the See falls vacant and the College gathers
-- (Pope_Succession). If they fail the realm loses papal favour, Catholic realms think less of it for some years, and the Pope may
-- excommunicate it. Returns {success, excommunicated} or nil if not allowed.
function Assassinate_Pope_Pope_College(faction_name)
	local status = Get_Pope_Assassination_Pope_College(faction_name);

	if not status.allowed then
		Log_Conclave(faction_name.." cannot send assassins after the Pope: "..tostring(status.reason));
		return nil;
	end

	local outcome = {success = cm:random_number(100) <= status.chance, excommunicated = false};

	POPE_ASSASSINATION_TRIED[faction_name] = CURRENT_POPE;
	Log_Conclave(faction_name.." sends assassins after the Pope ("..tostring(status.regions).." regions, assassins "..tostring(status.assassins)..
		" of level "..tostring(POPE_ASSASSINATION_AGENT_MIN_LEVEL).."-"..tostring(POPE_ASSASSINATION_AGENT_HIGH_LEVEL - 1).." and "..
		tostring(status.assassins_high).." of "..tostring(POPE_ASSASSINATION_AGENT_HIGH_LEVEL).."+, spies "..tostring(status.spies).." and "..
		tostring(status.spies_high)..", "..tostring(status.chance).."%): "..
		(outcome.success and "he is dead." or "they fail ("..status.severity.." consequences)."));

	if outcome.success then
		Message_Pope_College(faction_name, "message_event_text_text_mk_event_pope_assassination_title",
			"message_event_text_text_mk_event_pope_assassination_success_primary",
			"message_event_text_text_mk_event_pope_assassination_success_secondary", 707);
		CURRENT_POPE = CURRENT_POPE + 1;
		LAST_POPE = cm:model():turn_number();

		if cm:is_multiplayer() then
			POPE_ASSASSINATION_SUCCESSION = faction_name;
			return outcome;
		end

		Pope_Succession(faction_name);
		return outcome;
	end

	Subtract_Pope_Favour(faction_name, status.favour, "pope_assassination");
	cm:apply_effect_bundle(POPE_ASSASSINATION_BUNDLE[status.severity], faction_name, status.years * Pope_Turns_Per_Year());

	if status.excommunication > 0 and cm:random_number(100) <= status.excommunication then
		Log_Conclave("  The Pope excommunicates "..faction_name.." ("..tostring(status.excommunication).."%).");
		outcome.excommunicated = true;
		Force_Excommunication(faction_name);
	end

	return outcome;
end

-- For the HRE: the Pope supports another realm and the Emperor's papal favour is 3 or less, so the Pope wants a pretender
-- (mechanics_hre_factions.lua; the Pope's realm is his pick if it lies outside the Empire).
function Pope_Opposes_Emperor_Pope_College(emperor_key)
	return PAPAL_FAVOUR_SYSTEM_ACTIVE == true and POPE_CONTROLLING_FACTION ~= PAPAL_STATES_KEY and POPE_CONTROLLING_FACTION ~= emperor_key
		and not Is_Sede_Vacante_Pope_College() and Get_Faction_Favour_Pope_College(emperor_key) <= 3;
end

---------------------------------------------------------------------------- The panel's actions in MP

COLLEGE_MP_CARDINAL_KINDS = {["gifts"] = true, ["pressure"] = true, ["unseat"] = true};
COLLEGE_MP_POPE_KINDS = {["gifts"] = true, ["pressure"] = true};

function College_Approach_MP_Click(sender, data)
	local cardinal = COLLEGE_OF_CARDINALS[data.cardinal or ""];
	local name = cardinal and cardinal.name;
	local outcome = nil;

	if FACTION_TURN == sender and cardinal and COLLEGE_MP_CARDINAL_KINDS[data.kind] then
		outcome = Approach_Cardinal_Pope_College(sender, data.cardinal, data.kind);
	end

	College_MP_Result_Pope_College(sender, "approach", data, outcome, name);
end

function College_Pope_MP_Click(sender, data)
	local name = College_MP_Pope_Name_Pope_College(sender);
	local outcome = nil;

	if FACTION_TURN == sender and data.pope == tostring(CURRENT_POPE) and COLLEGE_MP_POPE_KINDS[data.kind] then
		outcome = Approach_Pope_Pope_College(sender, data.kind);
	end

	College_MP_Result_Pope_College(sender, "pope", data, outcome, name);
end

function College_Assassinate_MP_Click(sender, data)
	local name = College_MP_Pope_Name_Pope_College(sender);
	local outcome = nil;

	if FACTION_TURN == sender and data.pope == tostring(CURRENT_POPE) then
		outcome = Assassinate_Pope_Pope_College(sender);
	end

	College_MP_Result_Pope_College(sender, "assassinate", data, outcome, name);
end

function College_Crusade_MP_Click(sender, data)
	local outcome = nil;

	if FACTION_TURN == sender and data.pope == tostring(CURRENT_POPE) and data.target then
		outcome = {success = Request_Crusade_Pope_College(sender, data.target)};
	end

	College_MP_Result_Pope_College(sender, "crusade", data, outcome, nil);
end

function College_MP_Pope_Name_Pope_College(sender)
	if sender == cm:get_local_faction() and Get_Pope_Name_Pope_UI then
		return Get_Pope_Name_Pope_UI();
	end

	return nil;
end

function College_MP_Result_Pope_College(sender, action, data, outcome, name)
	if sender == cm:get_local_faction() and College_MP_Result_Pope_UI then
		local ok, err = pcall(College_MP_Result_Pope_UI, action, data, outcome, name);

		if not ok then
			Log_Conclave("UI ERROR (College result): "..tostring(err));
		end
	end
end

---------------------------------------------------------------------------- Election

-- The Curia's candidate: the next Pope of POPE_LIST, by his own name when he's known (a cardinal of the roster, or POPE_NAMES_BEFORE_ELECTION).
-- Returns {name (display), key (roster id or nil), nature}.
function Get_Curia_Candidate_Pope_College(pope_index, roman_name)
	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		if v.pope > 0 and v.pope == pope_index then
			return {name = v.name, key = k, nature = v.nature, age = Get_Cardinal_Age_Pope_College(v)};
		end
	end

	local pope = POPE_LIST[pope_index];

	if pope and POPE_NAMES_BEFORE_ELECTION[pope.id] then
		return {name = POPE_NAMES_BEFORE_ELECTION[pope.id], key = nil, nature = nil};
	end

	return {name = Name_Pope_College(roman_name), key = nil, nature = nil};
end

-- Whether a realm's cardinals can vote for it: it must be Catholic, alive and not excommunicated. Otherwise they vote with the Curia.
function Can_Field_Party_Pope_College(faction_name)
	if faction_name == PAPAL_STATES_KEY or FACTION_EXCOMMUNICATED[faction_name] == true then
		return false;
	end

	local faction = cm:model():world():faction_by_key(faction_name);

	return faction ~= nil and faction:state_religion() == "att_rel_chr_catholic";
end

-- A realm's draw for a place among the candidates, made the first time it is needed and kept until the next election, so the panels and
-- the ballots of a vacancy agree.
function Get_Tie_Roll_Pope_College(faction_name)
	if not CONCLAVE_TIE_ROLL[faction_name] then
		CONCLAVE_TIE_ROLL[faction_name] = cm:random_number(1000);
	end

	return CONCLAVE_TIE_ROLL[faction_name];
end

-- The candidates besides the Curia's own, and every member. Party = {faction, candidate (member), size, favour, regions, curia}. The realms
-- with the most cardinals stand (COLLEGE_OF_CARDINALS_MAX_PARTY_CANDIDATES); ties go to the higher papal favour, then more regions, then a
-- draw. If fewer realms have cardinals, senior cardinals of the Curia stand in the empty places (curia = true, faction PAPAL_STATES_KEY).
-- A realm that sold its votes to the player for this vacancy stands aside (2026-11-13): its cardinals vote for the player's man, so
-- its own would only fill a place with no votes; the realm with the next most cardinals stands instead.
function Get_Conclave_Candidates_Pope_College(read_only, roll_ties)
	local members = Get_Members_Pope_College(read_only);
	local parties = {};
	local by_faction = {};

	for i = 1, #members do
		local faction_name = members[i].support;

		if Can_Field_Party_Pope_College(faction_name) and not Is_Pledged_Pope_College(faction_name) then
			if not by_faction[faction_name] then
				local regions = cm:model():world():faction_by_key(faction_name):region_list():num_items();

				by_faction[faction_name] = {faction = faction_name, candidate = members[i], size = 0, order = i, favour = Get_Faction_Favour_Pope_College(faction_name),
					regions = regions};
				table.insert(parties, by_faction[faction_name]);
			end

			by_faction[faction_name].size = by_faction[faction_name].size + 1;
		end
	end

	table.sort(parties, function(a, b)
		if a.size ~= b.size then
			return a.size > b.size;
		elseif a.favour ~= b.favour then
			return a.favour > b.favour;
		elseif a.regions ~= b.regions then
			return a.regions > b.regions;
		end

		local roll_a = (read_only and not roll_ties) and (CONCLAVE_TIE_ROLL[a.faction] or 0) or Get_Tie_Roll_Pope_College(a.faction);
		local roll_b = (read_only and not roll_ties) and (CONCLAVE_TIE_ROLL[b.faction] or 0) or Get_Tie_Roll_Pope_College(b.faction);

		if roll_a ~= roll_b then
			return roll_a > roll_b;
		end

		return a.order < b.order;
	end);

	while #parties > COLLEGE_OF_CARDINALS_MAX_PARTY_CANDIDATES do
		table.remove(parties);
	end

	-- With no realm or only one standing, the Curia fills the places with its own senior men (bishops first, then the longest serving),
	-- never one it means to make Pope later (pope > 0). Its cardinals still vote for its candidate (Hold_Conclave_Pope_College).
	for i = 1, #members do
		if #parties >= COLLEGE_OF_CARDINALS_MAX_PARTY_CANDIDATES then
			break;
		end

		if members[i].support == PAPAL_STATES_KEY and members[i].pope == 0 then
			table.insert(parties, {faction = PAPAL_STATES_KEY, candidate = members[i], size = 0, order = i, favour = 0, regions = 0, curia = true});
		end
	end

	return members, parties;
end

function Peek_Conclave_Candidates_Pope_College()
	return Get_Conclave_Candidates_Pope_College(true);
end

function Roll_Conclave_Ties_Pope_College()
	Get_Conclave_Candidates_Pope_College(true, true);
end

-- The cardinals who will vote for the realm's candidate (none if it can't stand one).
function Count_Faction_Votes_Pope_College(faction_name)
	return Can_Field_Party_Pope_College(faction_name) and Count_Faction_Supporters_Pope_College(faction_name) or 0;
end

-- The Pope's time is up (single player): the See falls vacant and the cardinals gather in Rome. The first ballot is held at the start of the
-- next turn (FactionTurnStart_Pope_College), so the realms have a turn to win cardinals. Every Catholic player is told, except quiet_faction
-- (whose assassins killed him; it has its own message).
function Open_Sede_Vacante_Pope_College(roman_name, roman_age, quiet_faction)
	CONCLAVE_VACANCY_TURN = cm:model():turn_number();
	CONCLAVE_VACANCY_NAME = roman_name;
	CONCLAVE_VACANCY_AGE = roman_age;
	CONCLAVE_LAST_BALLOT_TURN = CONCLAVE_VACANCY_TURN;
	CONCLAVE_BALLOTS = 0;
	CONCLAVE_ACCESSION = {};
	CONCLAVE_STRAY = {};
	CONCLAVE_MP_VOTES = {};
	Log_Conclave("SEDE VACANTE: the cardinals gather in Rome; the first ballot is next turn (the Curia's candidate will reign as "..Name_Pope_College(roman_name)..").");

	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);

		if current_faction:state_religion() == "att_rel_chr_catholic" and current_faction:name() ~= quiet_faction then
			Message_Pope_College(current_faction:name(), "message_event_text_text_mk_event_pope_sede_vacante_title",
				"message_event_text_text_mk_event_pope_sede_vacante_primary", "message_event_text_text_mk_event_pope_sede_vacante_secondary", 666);
		end
	end

	Offer_Votes_Pope_College();
	Pope_Button_Check();
end

-- The loc key of a realm's name as the game shows it (its level name once it has risen, as Force_Excommunication gives it).
function Get_Faction_Name_Key_Pope_College(faction_name)
	if FACTIONS_DFN_LEVEL and FACTIONS_DFN_LEVEL[faction_name] and FACTIONS_DFN_LEVEL[faction_name] > 1 then
		return "campaign_localised_strings_string_"..faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]);
	end

	return "factions_screen_name_"..faction_name;
end

-- The gold the waiting offer of votes asks: COLLEGE_VOTE_OFFER_COST_PER_CARDINAL for each of the realm's cardinals.
function Get_Vote_Offer_Price_Pope_College(faction_name)
	if cm:is_multiplayer() and faction_name then
		local offer = COLLEGE_VOTE_OFFER_MP[faction_name];

		return offer and (tonumber(offer[3]) * COLLEGE_VOTE_OFFER_COST_PER_CARDINAL) or 0;
	end

	return COLLEGE_VOTE_OFFER_CARDINALS * COLLEGE_VOTE_OFFER_COST_PER_CARDINAL;
end

function Vote_Offer_Free_Pope_College(realm, player_faction_name)
	if not cm:is_multiplayer() then
		return true;
	end

	if COLLEGE_VOTE_PLEDGE[realm] == CONCLAVE_VACANCY_TURN then
		return false;
	end

	for _, faction_name in ipairs(Sorted_Keys_Pope_College(COLLEGE_VOTE_OFFER_MP)) do
		local offer = COLLEGE_VOTE_OFFER_MP[faction_name];

		if faction_name ~= player_faction_name and offer[1] == realm and tonumber(offer[2]) == CONCLAVE_VACANCY_TURN then
			return false;
		end
	end

	return true;
end

-- The See has fallen vacant: one AI realm may offer the player its cardinals' votes in this election, for COLLEGE_VOTE_OFFER_COST_PER_CARDINAL
-- gold for each of them. The player must stand a candidate and be able to pay; the realm is the Catholic AI realm with the most cardinals (at
-- least COLLEGE_VOTE_OFFER_MIN_CARDINALS; ties: the larger realm), not at war with the player. A message names it with its cardinals and
-- price, then the dilemma for that many cardinals asks (its text gets the realm's name when it opens). Returns the realm's key, or nil.
function Offer_Votes_Pope_College(player_faction_name)
	if cm:is_multiplayer() and not player_faction_name then
		return nil;
	end

	player_faction_name = player_faction_name or cm:get_local_faction();
	local player_faction = cm:model():world():faction_by_key(player_faction_name);
	local members, parties = Get_Conclave_Candidates_Pope_College();
	local standing = false;

	for i = 1, #parties do
		if parties[i].faction == player_faction_name then
			standing = true;
		end
	end

	if not standing then
		return nil;
	end

	local counts = Count_Supporters_Pope_College();
	local faction_list = cm:model():world():faction_list();
	local best, best_count, best_regions = nil, 0, 0;

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);
		local faction_name = current_faction:name();
		local count = counts[faction_name] or 0;

		if faction_name ~= player_faction_name and not current_faction:is_human() and count >= COLLEGE_VOTE_OFFER_MIN_CARDINALS and Can_Field_Party_Pope_College(faction_name)
		and FactionIsAlive(faction_name) == true and not current_faction:at_war_with(player_faction) and Vote_Offer_Free_Pope_College(faction_name, player_faction_name) then
			local regions = current_faction:region_list():num_items();

			if best == nil or count > best_count or (count == best_count and regions > best_regions) then
				best, best_count, best_regions = faction_name, count, regions;
			end
		end
	end

	-- (No dilemma for more than COLLEGE_OF_CARDINALS_MAX_SIZE cardinals: the College never holds more.)
	if not best or best_count > COLLEGE_OF_CARDINALS_MAX_SIZE or player_faction:treasury() < best_count * COLLEGE_VOTE_OFFER_COST_PER_CARDINAL
	or cm:random_number(100) > COLLEGE_VOTE_OFFER_CHANCE then
		return nil;
	end

	if cm:is_multiplayer() then
		COLLEGE_VOTE_OFFER_MP[player_faction_name] = {best, tostring(CONCLAVE_VACANCY_TURN), tostring(best_count)};
	else
		COLLEGE_VOTE_OFFER = best;
		COLLEGE_VOTE_OFFER_TURN = CONCLAVE_VACANCY_TURN;
		COLLEGE_VOTE_OFFER_CARDINALS = best_count;
	end

	Log_Conclave(best.." offers "..player_faction_name.." the votes of its "..tostring(best_count).." cardinals for "..tostring(Get_Vote_Offer_Price_Pope_College(player_faction_name))..
		" gold ("..tostring(COLLEGE_VOTE_OFFER_COST_PER_CARDINAL).." each).");
	Message_Pope_College(player_faction_name, "message_event_text_text_mk_event_college_of_cardinals_vote_offer_title", Get_Faction_Name_Key_Pope_College(best),
		"message_event_text_text_mk_event_college_of_cardinals_vote_offer_secondary_"..tostring(best_count), 701);
	cm:trigger_dilemma(player_faction_name, COLLEGE_VOTE_OFFER_DILEMMA_PREFIX..tostring(best_count));

	return best;
end

-- Whether a dilemma is one of the offers of votes (COLLEGE_VOTE_OFFER_DILEMMA_PREFIX..n).
function Is_Vote_Offer_Dilemma_Pope_College(dilemma)
	return string.sub(dilemma, 1, #COLLEGE_VOTE_OFFER_DILEMMA_PREFIX) == COLLEGE_VOTE_OFFER_DILEMMA_PREFIX;
end

-- The player's answer to the offer of votes. Accepted (choice 0; the dilemma's payload took the gold): the realm is paid, and its cardinals
-- vote for the player's candidate on every ballot of that vacancy.
function Answer_Vote_Offer_Pope_College(faction_name, choice)
	if cm:is_multiplayer() then
		Answer_Vote_Offer_MP_Pope_College(faction_name, choice);
		return;
	end

	local realm = COLLEGE_VOTE_OFFER;
	local price = Get_Vote_Offer_Price_Pope_College();

	COLLEGE_VOTE_OFFER = "";
	COLLEGE_VOTE_OFFER_CARDINALS = 0;

	if realm == "" then
		return;
	end

	if choice == 0 then
		COLLEGE_VOTE_PLEDGE[realm] = COLLEGE_VOTE_OFFER_TURN;
		cm:treasury_mod(realm, price);
		Log_Conclave(faction_name.." pays "..tostring(price).." for the votes of "..realm.."'s cardinals.");
	else
		Log_Conclave(faction_name.." refuses "..realm.."'s offer of votes.");
	end
end

function Answer_Vote_Offer_MP_Pope_College(faction_name, choice)
	local offer = COLLEGE_VOTE_OFFER_MP[faction_name];

	COLLEGE_VOTE_OFFER_MP[faction_name] = nil;

	if not offer then
		return;
	end

	local realm = offer[1];
	local price = tonumber(offer[3]) * COLLEGE_VOTE_OFFER_COST_PER_CARDINAL;

	if choice == 0 then
		if tonumber(offer[2]) == CONCLAVE_VACANCY_TURN then
			COLLEGE_VOTE_PLEDGE[realm] = CONCLAVE_VACANCY_TURN;
			COLLEGE_VOTE_PLEDGE_BUYER[realm] = faction_name;
		end

		cm:treasury_mod(realm, price);
		Log_Conclave(faction_name.." pays "..tostring(price).." for the votes of "..realm.."'s cardinals.");
	else
		Log_Conclave(faction_name.." refuses "..realm.."'s offer of votes.");
	end
end

function Begin_Conclave_MP_Pope_College()
	local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);
	local votes = CONCLAVE_MP_VOTES;

	CONCLAVE_MP_VOTES = {};
	CONCLAVE_PENDING_LATE_POPE = "";

	if papacy and papacy:has_faction_leader() then
		CONCLAVE_PENDING_LATE_POPE = papacy:faction_leader():get_forename();
	end

	return Hold_Conclave_Pope_College(CONCLAVE_VACANCY_NAME, CONCLAVE_VACANCY_AGE, false, nil, votes);
end

function Conclave_Vote_MP_Pope_College(sender, data)
	local candidate = data.candidate;

	if PAPAL_FAVOUR_SYSTEM_ACTIVE and CONCLAVE_VACANCY_TURN > 0 and FACTION_TURN == sender and data.vacancy == tostring(CONCLAVE_VACANCY_TURN)
	and data.ballot == tostring(CONCLAVE_BALLOTS) and Count_Faction_Votes_Pope_College(sender) > 0
	and (candidate == "curia" or (candidate ~= nil and COLLEGE_OF_CARDINALS[candidate] ~= nil)) then
		CONCLAVE_MP_VOTES[sender] = candidate;
		Log_Conclave(sender.." directs its cardinals to "..candidate.." for ballot "..tostring(CONCLAVE_BALLOTS + 1)..".");
	end
end

function Send_Conclave_Vote_Pope_College(candidate)
	if not cm:is_multiplayer() or not MP_Send or type(candidate) ~= "string" or candidate == "" or CONCLAVE_VACANCY_TURN == 0 then
		return false;
	end

	return MP_Send("conclave_vote", {ballot = tostring(CONCLAVE_BALLOTS), candidate = candidate, vacancy = tostring(CONCLAVE_VACANCY_TURN)});
end

function Get_Vote_Choice_Pope_College(candidate, parties)
	if candidate == "curia" then
		return 0;
	end

	for i = 1, #parties do
		if candidate ~= nil and parties[i].candidate.key == candidate then
			return i;
		end
	end

	return nil;
end

function Get_Conclave_Players_Pope_College(player_faction_name, player_choice, mp_votes, parties)
	local players, player_list = {}, {};

	if not cm:is_multiplayer() then
		players[player_faction_name] = {choice = player_choice, votes = 0, deserted = 0};
		table.insert(player_list, player_faction_name);
		return players, player_list;
	end

	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);

		if current_faction:is_human() then
			local faction_name = current_faction:name();

			players[faction_name] = {choice = Get_Vote_Choice_Pope_College((mp_votes or {})[faction_name], parties), votes = 0, deserted = 0};
			table.insert(player_list, faction_name);
		end
	end

	return players, player_list;
end

-- A ballot (single player). A Catholic player gets the Conclave panel: to choose who the cardinals supporting him vote for if he has any,
-- otherwise to see the result. If the panel can't be shown, the election goes ahead without it.
function Begin_Conclave_Pope_College(roman_name, roman_age)
	local faction_name = cm:get_local_faction();
	local faction = cm:model():world():faction_by_key(faction_name);
	local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);

	CONCLAVE_PENDING_LATE_POPE = "";

	if papacy and papacy:has_faction_leader() then
		CONCLAVE_PENDING_LATE_POPE = papacy:faction_leader():get_forename();
	end

	if faction:state_religion() ~= "att_rel_chr_catholic" then
		Hold_Conclave_Pope_College(roman_name, roman_age, false, nil);
		return;
	end

	if Count_Faction_Votes_Pope_College(faction_name) > 0 then
		CONCLAVE_PENDING_NAME = roman_name;
		CONCLAVE_PENDING_AGE = roman_age;
		Log_Conclave("Election waits for the player's vote.");

		if not Open_Conclave_Panel_Pope_UI(nil) then
			Resolve_Pending_Conclave_Pope_College(nil);
		end
	else
		Open_Conclave_Panel_Pope_UI(Hold_Conclave_Pope_College(roman_name, roman_age, false, nil));
	end
end

-- Holds the waiting election. player_choice: nil = the player's cardinals vote for his own candidate (if he has one, else the Curia's),
-- 0 = the Curia's candidate, 1 or more = a realm's candidate (in Get_Conclave_Candidates_Pope_College order).
function Resolve_Pending_Conclave_Pope_College(player_choice)
	if CONCLAVE_PENDING_NAME == "" then
		return nil;
	end

	local roman_name = CONCLAVE_PENDING_NAME;
	local roman_age = CONCLAVE_PENDING_AGE;

	CONCLAVE_PENDING_NAME = "";
	CONCLAVE_PENDING_AGE = 0;

	return Hold_Conclave_Pope_College(roman_name, roman_age, false, player_choice);
end

-- Whether the realm's cardinals were sold to the player for this vacancy's ballots (Answer_Vote_Offer_Pope_College).
function Is_Pledged_Pope_College(faction_name)
	local buyer = Get_Pledge_Buyer_Pope_College(faction_name);

	return CONCLAVE_VACANCY_TURN > 0 and COLLEGE_VOTE_PLEDGE[faction_name] == CONCLAVE_VACANCY_TURN and buyer ~= nil and faction_name ~= buyer;
end

function Get_Pledge_Buyer_Pope_College(faction_name)
	if cm:is_multiplayer() then
		return COLLEGE_VOTE_PLEDGE_BUYER[faction_name];
	end

	return cm:get_local_faction();
end

-- The cardinals whose realms were paid to vote for the player's candidate in this vacancy.
function Count_Pledged_Votes_Pope_College()
	local pledged = 0;

	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		if Is_Pledged_Pope_College(v.support) and Get_Pledge_Buyer_Pope_College(v.support) == cm:get_local_faction() then
			pledged = pledged + 1;
		end
	end

	return pledged;
end

-- A cardinal whose realm stands no candidate: CONCLAVE_STRAY_CURIA_CHANCE percent he backs the Curia's candidate, otherwise one of the
-- realms' candidates at random. He keeps him for the vacancy (CONCLAVE_STRAY) while he stands. Returns the choice (0 = the Curia's).
function Stray_Vote_Pope_College(member, parties, party_index)
	local backed = CONCLAVE_STRAY[member.key];

	if backed ~= PAPAL_STATES_KEY and not party_index[backed] then
		backed = PAPAL_STATES_KEY;

		if #parties > 0 and cm:random_number(100) > CONCLAVE_STRAY_CURIA_CHANCE then
			backed = parties[cm:random_number(#parties)].faction;
		end

		CONCLAVE_STRAY[member.key] = backed;
		Log_Conclave("  Cardinal "..member.name.." ("..member.key..") of "..member.support..", which stands no candidate, backs "..
			((backed == PAPAL_STATES_KEY) and "the Curia's candidate" or (backed.."'s candidate"))..".");
	end

	return party_index[backed] or 0;
end

-- Two-thirds of the votes cast (Licet de vitanda, Third Lateran Council, 1179).
function Get_Votes_Needed_Pope_College(total_votes)
	return math.ceil((total_votes * 2) / 3);
end

-- Holds a ballot. Two-thirds of the votes elect; otherwise the See stays vacant and the College votes again next turn (see
-- FactionTurnStart_Pope_College), until CONCLAVE_LOCK_IN_YEARS of vacancy, when the most votes decide (a tie for first elects nobody: they vote again).
-- roman_name/roman_age are the Curia's candidate (next Pope of POPE_LIST, names key).
-- Returns the result for the Conclave panel: {roman_name, curia (Get_Curia_Candidate_Pope_College), parties, votes[0..n], voter_factions[0..n]
-- (index 0 = the Curia's candidate; each vote listed under the realm its cardinal supports, the candidate's own side first), winner (0 = Curia, -1 = debug winner who wasn't a candidate, -2 = nobody), winning_member, pope_name, player_votes, deserted
-- (the player's cardinals who voted with the Curia instead), total_votes, needed, vacant, locked_in, tied, late_pope, backed_winner (the player's
-- cardinals elected another realm's candidate)}.
function Hold_Conclave_Pope_College(roman_name, roman_age, debug_human_wins, player_choice, mp_votes)
	local members, parties = Get_Conclave_Candidates_Pope_College();
	local player_faction_name = cm:get_local_faction();
	local curia = Get_Curia_Candidate_Pope_College(CURRENT_POPE, roman_name);
	local turn_number = cm:model():turn_number();
	local party_index = {};
	local ballot = {}; -- Cardinal id -> the candidate he voted for (0 = the Curia's).
	local result = {roman_name = roman_name, curia = curia, parties = parties, votes = {}, voter_factions = {}, winner = 0, player_votes = 0,
		pledged = 0, deserted = 0, total_votes = #members, needed = Get_Votes_Needed_Pope_College(#members), vacant = false, locked_in = false,
		late_pope = CONCLAVE_PENDING_LATE_POPE};
	local debug_vacancy = false;

	-- Test build: the test election's first ballot is deadlocked, its next one goes to the player's candidate.
	if CONCLAVE_DEBUG_STAGE == 1 then
		CONCLAVE_DEBUG_STAGE = 2;
		debug_vacancy = CONCLAVE_DEBUG_FORCE_VACANCY;
		debug_human_wins = debug_human_wins or (CONCLAVE_DEBUG_HUMAN_WINS and not debug_vacancy);
	elseif CONCLAVE_DEBUG_STAGE == 2 then
		CONCLAVE_DEBUG_STAGE = 3;
		debug_human_wins = debug_human_wins or CONCLAVE_DEBUG_HUMAN_WINS;
	end

	if player_choice ~= nil and (player_choice < 0 or player_choice > #parties) then
		player_choice = nil;
	end

	for i = 0, #parties do
		result.votes[i] = 0;
		result.voter_factions[i] = {};
	end

	-- Only the realms' candidates: the Curia's cardinals vote for its own candidate, not for a man of the Curia standing in an empty place.
	for i = 1, #parties do
		if not parties[i].curia then
			party_index[parties[i].faction] = i;
		end
	end

	local players, player_list = Get_Conclave_Players_Pope_College(player_faction_name, player_choice, mp_votes, parties);

	Log_Conclave("ELECTION: the Curia's candidate "..curia.name.." ("..Name_Pope_College(roman_name).."), "..tostring(#members).." cardinals ("..tostring(result.needed)..
		" votes elect), "..tostring(#parties).." more candidates.");

	for i = 1, #parties do
		if parties[i].curia then
			Log_Conclave("  Candidate "..tostring(i)..": "..parties[i].candidate.name.." of the Curia, in a realm's empty place");
		else
			Log_Conclave("  Candidate "..tostring(i)..": "..parties[i].candidate.name.." for "..parties[i].faction.." ("..tostring(parties[i].size).." cardinals)");
		end
	end

	-- Cardinals of the Curia vote for the Curia's candidate, the others for their realm's candidate; a cardinal whose realm stands no candidate
	-- backs the Curia's or a realm's (Stray_Vote_Pope_College), unless they went over to a front-runner earlier in this vacancy. The cardinals
	-- supporting the player vote as he chose (the Curia's candidate if he didn't and has none), and those of a realm that sold him its votes
	-- for this vacancy vote for his candidate. A cardinal won by pressure may still vote with the Curia.
	for i = 1, #members do
		local member = members[i];
		local faction_name = member.support;
		local player = players[faction_name];
		local buyer = Get_Pledge_Buyer_Pope_College(faction_name);
		local choice = party_index[faction_name] or 0;
		local accession = CONCLAVE_ACCESSION[member.key];

		if not party_index[faction_name] and not player and Can_Field_Party_Pope_College(faction_name)
		and not (Is_Pledged_Pope_College(faction_name) and party_index[buyer]) then
			choice = Stray_Vote_Pope_College(member, parties, party_index);
		end

		if accession == PAPAL_STATES_KEY then
			choice = 0;
		elseif accession and party_index[accession] then
			choice = party_index[accession];
		end

		if player and Can_Field_Party_Pope_College(faction_name) then
			player.votes = player.votes + 1;

			if player.choice ~= nil then
				choice = player.choice;
			end
		end

		if Is_Pledged_Pope_College(faction_name) and party_index[buyer] then
			choice = party_index[buyer];
			result.pledged = result.pledged + 1;
		end

		if choice ~= 0 and member.coerced and cm:random_number(100) <= (COLLEGE_OF_CARDINALS_COERCED_DESERTION[member.nature] or 25) then
			Log_Conclave("  Cardinal "..member.name.." ("..member.key..") was coerced by "..faction_name.." and votes with the Curia.");
			choice = 0;

			if player then
				player.deserted = player.deserted + 1;
			end
		end

		ballot[member.key] = choice;
		result.votes[choice] = result.votes[choice] + 1;
		-- The board shows each vote with the flag of the realm its cardinal supports, whoever he voted for (2026-11-13). Votes for the
		-- Curia's man used to all show the Papal flag, so a stray, coerced or crossing-over realm's cardinals seemed not to vote.
		table.insert(result.voter_factions[choice], faction_name);
	end

	if players[player_faction_name] then
		result.player_votes = players[player_faction_name].votes;
		result.deserted = players[player_faction_name].deserted;
	end

	-- Each candidate's flags grouped: his own side first, then each other realm's together, in the order they voted.
	for i = 0, #parties do
		local own = (i == 0 or parties[i].curia) and PAPAL_STATES_KEY or parties[i].faction;
		local order, count = {own}, {[own] = 0};

		for _, faction_name in ipairs(result.voter_factions[i]) do
			if not count[faction_name] then
				count[faction_name] = 0;
				table.insert(order, faction_name);
			end

			count[faction_name] = count[faction_name] + 1;
		end

		result.voter_factions[i] = {};

		for _, faction_name in ipairs(order) do
			for j = 1, count[faction_name] do
				table.insert(result.voter_factions[i], faction_name);
			end
		end
	end

	-- The front-runner has the most votes. A tie for first place has none, and elects nobody (the Curia gets no casting vote).
	local leader = 0;
	local max_votes = result.votes[0];
	local tied = false;

	for i = 1, #parties do
		if result.votes[i] > max_votes then
			leader = i;
			max_votes = result.votes[i];
			tied = false;
		elseif result.votes[i] == max_votes then
			tied = true;
		end
	end

	result.tied = tied;

	if tied then
		leader = 0;
	end

	result.locked_in = CONCLAVE_VACANCY_TURN > 0 and turn_number - CONCLAVE_VACANCY_TURN >= CONCLAVE_LOCK_IN_YEARS * Pope_Turns_Per_Year();

	local winner = nil;

	if not tied and (result.votes[leader] >= result.needed or result.locked_in) then
		winner = leader;
	end

	local summary = "  Result: Curia "..tostring(result.votes[0]);

	for i = 1, #parties do
		summary = summary..", "..parties[i].faction.." "..tostring(result.votes[i]);
	end

	Log_Conclave(summary..(tied and " (tie for first)" or "")..(result.locked_in and (tied and " - locked in, but tied: they vote again" or " - locked in, the most votes decide") or ""));

	if result.pledged > 0 then
		Log_Conclave("  "..tostring(result.pledged).." cardinals voted for "..player_faction_name.."'s candidate as their realms were paid to.");
	end

	if debug_vacancy then
		Log_Conclave("  DEBUG: the ballot is deadlocked.");
		winner = nil;
		result.locked_in = false;
	end

	local winning_member = nil;
	local winning_faction = nil;

	if winner and winner > 0 then
		winning_member = parties[winner].candidate;
		winning_faction = parties[winner].faction;
	end

	if debug_human_wins then
		for i = 1, #members do
			if members[i].support == player_faction_name then
				winning_member = members[i];
				winning_faction = player_faction_name;
				winner = party_index[player_faction_name] or -1;
				Log_Conclave("  DEBUG: the player's cardinal wins instead.");
				break;
			end
		end
	end

	if winner == nil then
		-- No Pope yet. The cardinals voting for someone else may go over to the front-runner before the next ballot.
		result.vacant = true;
		result.winner = -2;

		if CONCLAVE_VACANCY_TURN == 0 then
			CONCLAVE_VACANCY_TURN = turn_number;
			CONCLAVE_VACANCY_NAME = roman_name;
			CONCLAVE_VACANCY_AGE = roman_age;
		end

		CONCLAVE_LAST_BALLOT_TURN = turn_number;
		CONCLAVE_BALLOTS = CONCLAVE_BALLOTS + 1;
		if not tied then
			Accession_Pope_College(members, ballot, leader, parties, curia.key, players);
		end

		Log_Conclave("  Nobody has "..tostring(result.needed).." votes: the See stays vacant (since turn "..tostring(CONCLAVE_VACANCY_TURN)..").");

		if CONCLAVE_DEBUG_STAGE == 2 and not debug_vacancy then
			CONCLAVE_DEBUG_STAGE = 3;
		end

		return result;
	end

	-- Elected: the vacancy is over, and the votes sold for it and the draws for places among the candidates with it.
	COLLEGE_VOTE_PLEDGE = {};
	COLLEGE_VOTE_PLEDGE_BUYER = {};
	CONCLAVE_MP_VOTES = {};
	CONCLAVE_TIE_ROLL = {};
	CONCLAVE_VACANCY_TURN = 0;
	CONCLAVE_VACANCY_NAME = "";
	CONCLAVE_VACANCY_AGE = 0;
	CONCLAVE_LAST_BALLOT_TURN = turn_number;
	CONCLAVE_BALLOTS = 0;
	CONCLAVE_ACCESSION = {};
	CONCLAVE_STRAY = {};

	if CONCLAVE_DEBUG_STAGE == 2 then
		CONCLAVE_DEBUG_STAGE = 3;
	end

	result.winner = winner;
	result.winning_member = winning_member;

	if not winning_member then
		Log_Conclave("  The Curia's candidate "..curia.name.." is elected as "..Name_Pope_College(roman_name)..".");

		if curia.key then
			Remove_Cardinal_Pope_College(curia.key, "elected Pope");
		end

		local previous_controller = Set_Papal_Controller(PAPAL_STATES_KEY);

		result.pope_name = roman_name;
		Pope_Changeover(roman_name, roman_age, previous_controller);
		return result;
	end

	if winning_faction == PAPAL_STATES_KEY then
		-- A man of the Curia who stood in an empty place (only the player's cardinals vote for him): the Curia's Pope, under a regnal name of
		-- his own; no realm has his backing.
		local previous_controller = Set_Papal_Controller(PAPAL_STATES_KEY);

		result.pope_name = Get_Regnal_Name_Pope_College(CONCLAVE_PENDING_LATE_POPE, roman_name);
		Remove_Cardinal_Pope_College(winning_member.key, "elected Pope");
		Pope_Changeover(result.pope_name, winning_member.age, previous_controller);
		Log_Conclave("  "..winning_member.name.." of the Curia is elected as "..Name_Pope_College(result.pope_name)..".");
		return result;
	end

	local previous_controller = Set_Papal_Controller(winning_faction);

	-- He takes a regnal name of his own, not the late Pope's nor the one the Curia's candidate would have used (that Pope wasn't elected).
	result.pope_name = Get_Regnal_Name_Pope_College(CONCLAVE_PENDING_LATE_POPE, roman_name);

	local cqi = winning_member.character and winning_member.character:command_queue_index();

	Remove_Cardinal_Pope_College(winning_member.key, "elected Pope");
	Pope_Changeover(result.pope_name, winning_member.age, previous_controller);

	if cqi then
		-- A priest leaves his realm for Rome.
		cm:set_character_immortality("character_cqi:"..cqi, false);
		cm:kill_character("character_cqi:"..cqi, false, cm:is_multiplayer());
	end

	Log_Conclave("  "..winning_member.name.." ("..winning_faction..") is elected as "..Name_Pope_College(result.pope_name)..".");

	Gain_Backing_Favour_Pope_College(winning_faction);

	-- The player's cardinals voted for him, though he supports another realm (one deserting to the Curia doesn't count).
	for _, faction_name in ipairs(player_list) do
		local player = players[faction_name];

		if player.choice and player.choice > 0 and parties[player.choice].faction == winning_faction and winning_faction ~= faction_name
			and player.votes > player.deserted then
			if faction_name == player_faction_name then
				result.backed_winner = true;
			end

			Reward_Backing_Winner_Pope_College(faction_name, winning_faction);
		end
	end

	return result;
end

-- The player helped elect another realm's candidate: +COLLEGE_BACKED_WINNER_FAVOUR favour, and for COLLEGE_GOODWILL_YEARS the AI of the
-- realm he supports leans towards COLLEGE_GOODWILL_STANCE with the player (not while they are at war).
function Reward_Backing_Winner_Pope_College(faction_name, winner_faction_name)
	local faction = cm:model():world():faction_by_key(faction_name);

	Log_Conclave(faction_name.." helped elect "..winner_faction_name.."'s candidate: +"..tostring(COLLEGE_BACKED_WINNER_FAVOUR).." favour.");
	Add_Pope_Favour(faction_name, COLLEGE_BACKED_WINNER_FAVOUR, "backed_winner");

	if faction:at_war_with(cm:model():world():faction_by_key(winner_faction_name)) then
		return;
	end

	local key = cm:is_multiplayer() and (winner_faction_name.."|"..faction_name) or winner_faction_name;

	cm:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(winner_faction_name, faction_name, COLLEGE_GOODWILL_STANCE);
	COLLEGE_GOODWILL[key] = cm:model():turn_number() + (COLLEGE_GOODWILL_YEARS * Pope_Turns_Per_Year());
	Log_Conclave("  "..winner_faction_name.." is friendlier to "..faction_name.." until turn "..tostring(COLLEGE_GOODWILL[key])..".");
end

-- At the player's turn start: goodwill that has run its time ends. If the realm and the player are at war by then the stances between them
-- belong to the war (or the HRE's pretender quarrel, mkHRE SetFactionsHostile) and are left alone.
function Expire_Goodwill_Pope_College(faction)
	local turn_number = cm:model():turn_number();

	for _, key in ipairs(Sorted_Keys_Pope_College(COLLEGE_GOODWILL)) do
		local end_turn = COLLEGE_GOODWILL[key];
		local winner_faction_name, helper = string.match(key, "^(.-)|(.+)$");

		if not winner_faction_name then
			winner_faction_name, helper = key, faction:name();
		end

		if helper == faction:name() and turn_number >= end_turn then
			COLLEGE_GOODWILL[key] = nil;

			if FactionIsAlive(winner_faction_name) and not faction:at_war_with(cm:model():world():faction_by_key(winner_faction_name)) then
				cm:cai_strategic_stance_manager_clear_all_promotions_between_factions(winner_faction_name, faction:name());
			end

			Log_Conclave(winner_faction_name.."'s goodwill to "..faction:name().." has ended.");
		end
	end
end

---------------------------------------------------------------------------- Regnal names

local function Roman_Number_Pope_College(numeral)
	local values = {I = 1, V = 5, X = 10, L = 50, C = 100};
	local total = 0;

	for i = 1, #numeral do
		local value = values[string.sub(numeral, i, i)] or 0;
		local next_value = values[string.sub(numeral, i + 1, i + 1)] or 0;

		total = total + ((value < next_value) and -value or value);
	end

	return total;
end

-- The numbered names the game has: {by_name = {name -> {number -> names key}}, by_key = {names key -> {name, number}}}, from POPE_LIST's ids
-- ("Innocentius III") and POPE_REGNAL_EXTRA_KEYS.
function Get_Regnal_Index_Pope_College()
	local index = {by_name = {}, by_key = {}};
	local function add(id, key)
		local name, numeral = string.match(id, "^(%S+) ([IVXLC]+)$");

		if name then
			local number = Roman_Number_Pope_College(numeral);

			index.by_name[name] = index.by_name[name] or {};
			index.by_name[name][number] = key;
			index.by_key[key] = {name = name, number = number};
		end
	end

	for i = 1, #POPE_LIST do
		add(POPE_LIST[i].id, POPE_LIST[i].name);
	end

	for id, key in pairs(POPE_REGNAL_EXTRA_KEYS) do
		add(id, key);
	end

	return index;
end

function Get_Regnal_Count_Pope_College(name)
	return POPE_REGNAL_COUNT[name] or POPE_REGNAL_COUNT_1212[name] or 0;
end

-- A Pope has taken this name (names key): its number is now the highest for the name. Called by Pope_Changeover.
function Note_Regnal_Name_Pope_College(name_key)
	local regnal = Get_Regnal_Index_Pope_College().by_key[name_key];

	if regnal and regnal.number > Get_Regnal_Count_Pope_College(regnal.name) then
		POPE_REGNAL_COUNT[regnal.name] = regnal.number;
	end
end

-- The counts for a campaign without them (a new game, or a save from before regnal numbers): the names of 1212, then the Popes of POPE_LIST
-- up to the current one and the reigning Pope.
function Init_Regnal_Count_Pope_College()
	for name, number in pairs(POPE_REGNAL_COUNT_1212) do
		POPE_REGNAL_COUNT[name] = number;
	end

	for i = 1, math.min(CURRENT_POPE, #POPE_LIST) do
		Note_Regnal_Name_Pope_College(POPE_LIST[i].name);
	end

	local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);

	if papacy and papacy:has_faction_leader() then
		Note_Regnal_Name_Pope_College(papacy:faction_leader():get_forename());
	end
end

-- The names key for the next Pope to take this name (count + 1), or nil if the game has no such name.
function Get_Next_Regnal_Key_Pope_College(name)
	local numbers = Get_Regnal_Index_Pope_College().by_name[name];

	return numbers and numbers[Get_Regnal_Count_Pope_College(name) + 1];
end

-- The Curia's candidate of POPE_LIST takes his historical name with the number it has reached in this campaign (Innocentius V if a realm's
-- Pope was Innocentius IV), or his historical key if the game has no such name.
function Get_Curia_Regnal_Name_Pope_College(pope_index)
	local pope = POPE_LIST[pope_index];
	local name = string.match(pope.id, "^(%S+) [IVXLC]+$");

	return (name and Get_Next_Regnal_Key_Pope_College(name)) or pope.name;
end

-- A regnal name for a realm's cardinal elected Pope: any name with a next number the game has, but not the late Pope's name nor the one the
-- Curia's candidate (curia_name) would have taken. A generic name (no number) if there is none.
function Get_Regnal_Name_Pope_College(late_pope, curia_name)
	local index = Get_Regnal_Index_Pope_College();
	local taken = {};
	local names = {};

	for _, key in ipairs({late_pope, curia_name}) do
		if key and index.by_key[key] then
			taken[index.by_key[key].name] = true;
		end
	end

	for name, numbers in pairs(index.by_name) do
		if not taken[name] and Get_Next_Regnal_Key_Pope_College(name) then
			table.insert(names, name);
		end
	end

	table.sort(names);

	if #names > 0 then
		return Get_Next_Regnal_Key_Pope_College(names[cm:random_number(#names)]);
	end

	local start = cm:random_number(#GENERIC_POPE_NAMES);

	for i = 0, #GENERIC_POPE_NAMES - 1 do
		local name = GENERIC_POPE_NAMES[((start - 1 + i) % #GENERIC_POPE_NAMES) + 1];

		if name ~= late_pope then
			return name;
		end
	end

	return GENERIC_POPE_NAMES[1];
end

-- After a deadlocked ballot each cardinal who voted for someone other than the front-runner may go over to him for the rest of the vacancy
-- (CONCLAVE_ACCESSION_CHANCE). The player's cardinals vote as he directs, and the candidates themselves don't change sides.
function Accession_Pope_College(members, ballot, leader, parties, curia_key, players)
	local leader_key = PAPAL_STATES_KEY;
	local candidates = {};

	players = players or {[cm:get_local_faction()] = true};

	if leader > 0 and parties[leader].curia then
		-- A man of the Curia in an empty place leads only with the player's votes: nobody goes over to him.
		return;
	elseif leader > 0 then
		leader_key = parties[leader].faction;
	end

	if curia_key then
		candidates[curia_key] = true;
	end

	for i = 1, #parties do
		candidates[parties[i].candidate.key] = true;
	end

	for i = 1, #members do
		local key = members[i].key;

		if not players[members[i].support] and not candidates[key] and ballot[key] ~= leader and cm:random_number(100) <= CONCLAVE_ACCESSION_CHANCE then
			CONCLAVE_ACCESSION[key] = leader_key;
			Log_Conclave("  Cardinal "..members[i].name.." ("..key..") goes over to the front-runner ("..leader_key..").");
		end
	end
end

---------------------------------------------------------------------------- Test only

-- Test log only: once a year, who the cardinals support and how many Catholic priests exist at what level.
function Log_Census_Pope_College()
	local turn_number = cm:model():turn_number();

	if not CONCLAVE_LOG_ENABLED or turn_number - CONCLAVE_LAST_CENSUS_TURN < Pope_Turns_Per_Year() then
		return;
	end

	CONCLAVE_LAST_CENSUS_TURN = turn_number;

	local supporters = {};
	local support_order = {};
	local support_text = "";

	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		if not supporters[v.support] then
			supporters[v.support] = 0;
			table.insert(support_order, v.support);
		end

		supporters[v.support] = supporters[v.support] + 1;
	end

	table.sort(support_order);

	for i = 1, #support_order do
		support_text = support_text.." "..support_order[i]..":"..tostring(supporters[support_order[i]]);
	end

	Log_Conclave("CENSUS: College "..tostring(Count_Cardinals_Pope_College()).." cardinals. Support:"..support_text);

	local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);

	if papacy and papacy:has_faction_leader() then
		Log_Conclave("CENSUS: the Papal States' leader is "..Name_Pope_College(papacy:faction_leader():get_forename())..(Is_Sede_Vacante_Pope_College() and " (the See is vacant)." or "."));
	end

	local faction_list = cm:model():world():faction_list();
	local levels = {};
	local total = 0;

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);

		if current_faction:state_religion() == "att_rel_chr_catholic" and current_faction:name() ~= PAPAL_STATES_KEY then
			local character_list = current_faction:character_list();

			for j = 0, character_list:num_items() - 1 do
				local character = character_list:item_at(j);

				if character:character_type("dignitary") then
					total = total + 1;
					levels[character:rank()] = (levels[character:rank()] or 0) + 1;
				end
			end
		end
	end

	local level_text = "";

	for rank = 1, 10 do
		if levels[rank] then
			level_text = level_text.." L"..tostring(rank)..":"..tostring(levels[rank]);
		end
	end

	Log_Conclave("CENSUS: "..tostring(total).." Catholic priests. Levels:"..level_text);
end

-- Test only, when the campaign starts or a save loads (after the crusade script has set its timings): the player's cardinals topped up before
-- the test election, and the fast crusades (CONCLAVE_DEBUG_FAST_CRUSADES): every crusade CONCLAVE_DEBUG_CRUSADE_TURNS long, and the Fifth
-- moved to its test turns if it hasn't begun.
function Debug_Start_Pope_College()
	local faction = cm:model():world():faction_by_key(cm:get_local_faction());

	if CONCLAVE_DEBUG_STAGE < 1 and faction and faction:state_religion() == "att_rel_chr_catholic" then
		Debug_Top_Up_Pope_College(faction);
	end

	if CONCLAVE_DEBUG_RIVAL_PRIEST and not CONCLAVE_DEBUG_RIVAL_PRIEST_SEATED then
		Debug_Seat_Rival_Priest_Pope_College();
	end

	if not CONCLAVE_DEBUG_FAST_CRUSADES then
		return;
	end

	CRUSADE_DURATION = CONCLAVE_DEBUG_CRUSADE_TURNS;

	if CRUSADE_ACTIVE ~= true and tostring(CURRENT_CRUSADE + 1) == "5" and SCRIPTED_CRUSADES_LIST["5"] then
		if NEXT_CRUSADE_MESSAGE_TURN ~= -1 then
			NEXT_CRUSADE_MESSAGE_TURN = CONCLAVE_DEBUG_FIFTH_CRUSADE[2] - 1;
		end

		NEXT_CRUSADE_START_TURN = CONCLAVE_DEBUG_FIFTH_CRUSADE[2];
	end

	Log_Conclave("DEBUG: fast crusades - each lasts "..tostring(CRUSADE_DURATION).." turns; next crusade "..tostring(CURRENT_CRUSADE + 1).." due on turn "..
		tostring(NEXT_CRUSADE_START_TURN).." (announced on turn "..tostring(NEXT_CRUSADE_MESSAGE_TURN)..").");
end

-- Test only: CONCLAVE_DEBUG_RIVAL_PRIEST_FACTION's ruler sits in the College as its own priest-cardinal (see CONCLAVE_DEBUG_RIVAL_PRIEST).
function Debug_Seat_Rival_Priest_Pope_College()
	local faction = cm:model():world():faction_by_key(CONCLAVE_DEBUG_RIVAL_PRIEST_FACTION);

	CONCLAVE_DEBUG_RIVAL_PRIEST_SEATED = true;

	if not faction or faction:is_null_interface() or FactionIsAlive(CONCLAVE_DEBUG_RIVAL_PRIEST_FACTION) ~= true or not faction:has_faction_leader()
	or faction:state_religion() ~= "att_rel_chr_catholic" then
		Log_Conclave("DEBUG: "..CONCLAVE_DEBUG_RIVAL_PRIEST_FACTION.." can't have a priest-cardinal (gone, not Catholic or no ruler).");
		return;
	end

	local character = faction:faction_leader();
	local id = Add_Cardinal_Pope_College({name = Name_Pope_College(character:get_forename()), order = "priest", title = Get_Free_Title_Pope_College("priest"),
		age = character:age(), appointed = cm:model():turn_number(), death_turn = cm:model():turn_number(), nature = "timid",
		support = CONCLAVE_DEBUG_RIVAL_PRIEST_FACTION, home = faction:home_region():name(), cqi = tostring(character:cqi())});

	Log_Conclave("DEBUG: "..COLLEGE_OF_CARDINALS[id].name.." ("..id..") sits in the College as "..CONCLAVE_DEBUG_RIVAL_PRIEST_FACTION.."'s priest-cardinal, home "..
		COLLEGE_OF_CARDINALS[id].home..".");
end

-- Test only: with fast crusades the Pope's next crusade after the Fifth comes CONCLAVE_DEBUG_CRUSADE_GAP turns after it ends (called by the
-- crusade script's Get_Crusade_Interval_Crusades as the Fifth ends). Returns max, min.
function Debug_Crusade_Interval_Pope_College(max_turns, min_turns)
	if CONCLAVE_DEBUG and CONCLAVE_DEBUG_FAST_CRUSADES and CURRENT_CRUSADE == 5 then
		return CONCLAVE_DEBUG_CRUSADE_GAP[2], CONCLAVE_DEBUG_CRUSADE_GAP[1];
	end

	return max_turns, min_turns;
end

-- Test only: the player has at least CONCLAVE_DEBUG_PLAYER_CARDINALS cardinals, taken from the Curia's (not its future candidates).
function Debug_Top_Up_Pope_College(faction)
	local members = Get_Members_Pope_College();

	for i = 1, #members do
		if Count_Faction_Votes_Pope_College(faction:name()) >= CONCLAVE_DEBUG_PLAYER_CARDINALS then
			break;
		end

		if members[i].support == PAPAL_STATES_KEY and members[i].pope == 0 then
			Log_Conclave("DEBUG: cardinal "..members[i].name.." ("..members[i].key..") now supports the player for the test election.");
			Set_Support_Pope_College(members[i].key, faction:name());
		end
	end
end

-- Test only: the player's cardinals are kept from AI realms and the Curia until the test election is over.
function Debug_Keeps_Cardinal_Pope_College(support)
	return CONCLAVE_DEBUG and CONCLAVE_DEBUG_STAGE < 3 and support == cm:get_local_faction();
end

-- Test only: the See falls vacant (the first ballot is next turn) with the College as it stands, the player having at least
-- CONCLAVE_DEBUG_PLAYER_CARDINALS cardinals, topped up from the Curia's (not its candidate). Stage 1 = the first ballot is next (see
-- Hold_Conclave_Pope_College for CONCLAVE_DEBUG_FORCE_VACANCY / CONCLAVE_DEBUG_HUMAN_WINS).
function Debug_Conclave_Pope_College(faction)
	if faction:state_religion() ~= "att_rel_chr_catholic" then
		CONCLAVE_DEBUG_STAGE = 3;
		Log_Conclave("DEBUG: the player's faction is not Catholic, no test election.");
		return;
	end

	Debug_Top_Up_Pope_College(faction);
	CONCLAVE_DEBUG_STAGE = 1;
	Log_Conclave("DEBUG: test election, the player has "..tostring(Count_Faction_Votes_Pope_College(faction:name())).." votes.");
	CURRENT_POPE = CURRENT_POPE + 1;
	LAST_POPE = cm:model():turn_number();

	local name, age = Get_Roman_Candidate_Pope();

	Open_Sede_Vacante_Pope_College(name, age, nil);
end

--------------------------------------------------------------
----------------------- SAVING / LOADING ---------------------
--------------------------------------------------------------
-- Text fields can't hold commas or semicolons (SaveKeyPairTables separators); an empty title is saved as "-".
cm:register_saving_game_callback(
	function(context)
		local college = {};

		for k, v in pairs(COLLEGE_OF_CARDINALS) do
			local title = v.title;

			if title == "" then
				title = "-";
			end

			college[k] = {v.name, v.order, title, v.home, v.age, v.appointed, v.death_turn, v.support, v.nature, (v.cqi ~= "" and v.cqi or "-"), v.pope, v.approached,
				(v.hostile ~= "" and v.hostile or "-"), (v.coerced and "1" or "0"), (v.coerced_until or 0)};
		end

		SaveKeyPairTables(context, college, "COLLEGE_OF_CARDINALS");
		SaveKeyPairTable(context, COLLEGE_OF_CARDINALS_ENVOY, "COLLEGE_OF_CARDINALS_ENVOY");
		SaveKeyPairTable(context, COLLEGE_OF_CARDINALS_ENVOY_COUNT, "COLLEGE_OF_CARDINALS_ENVOY_COUNT");
		SaveKeyPairTable(context, COLLEGE_OF_CARDINALS_PRESSURE_TURN, "COLLEGE_OF_CARDINALS_PRESSURE_TURN");
		SaveKeyPairTable(context, COLLEGE_OF_CARDINALS_UNSEATED, "COLLEGE_OF_CARDINALS_UNSEATED");
		SaveKeyPairTable(context, COLLEGE_OF_CARDINALS_INTERCESSION, "COLLEGE_OF_CARDINALS_INTERCESSION");
		SaveKeyPairTable(context, COLLEGE_OF_CARDINALS_PROTEGES, "COLLEGE_OF_CARDINALS_PROTEGES");
		SaveKeyPairTable(context, POPE_BRIBE_TRIED, "POPE_BRIBE_TRIED");
		SaveKeyPairTable(context, POPE_THREAT_TRIED, "POPE_THREAT_TRIED");
		SaveKeyPairTable(context, POPE_ASSASSINATION_TRIED, "POPE_ASSASSINATION_TRIED");
		SaveKeyPairTable(context, COLLEGE_GOODWILL, "COLLEGE_GOODWILL");
		SaveKeyPairTable(context, COLLEGE_VOTE_PLEDGE, "COLLEGE_VOTE_PLEDGE");
		SaveKeyPairTable(context, COLLEGE_VOTE_PLEDGE_BUYER, "COLLEGE_VOTE_PLEDGE_BUYER");
		SaveKeyPairTables(context, COLLEGE_VOTE_OFFER_MP, "COLLEGE_VOTE_OFFER_MP");
		SaveKeyPairTable(context, COLLEGE_VOTE_OFFERED_MP, "COLLEGE_VOTE_OFFERED_MP");
		SaveKeyPairTable(context, CONCLAVE_MP_VOTES, "CONCLAVE_MP_VOTES");
		cm:save_value("COLLEGE_VOTE_OFFER", COLLEGE_VOTE_OFFER, context);
		cm:save_value("COLLEGE_VOTE_OFFER_TURN", COLLEGE_VOTE_OFFER_TURN, context);
		cm:save_value("COLLEGE_VOTE_OFFER_CARDINALS", COLLEGE_VOTE_OFFER_CARDINALS, context);
		SaveKeyPairTable(context, POPE_REGNAL_COUNT, "POPE_REGNAL_COUNT");
		cm:save_value("POPE_CRUSADE_REQUESTED", POPE_CRUSADE_REQUESTED, context);
		cm:save_value("POPE_ASSASSINATION_SUCCESSION", POPE_ASSASSINATION_SUCCESSION, context);
		SaveKeyPairTable(context, CONCLAVE_ACCESSION, "CONCLAVE_ACCESSION");
		SaveKeyPairTable(context, CONCLAVE_STRAY, "CONCLAVE_STRAY");
		SaveKeyPairTable(context, CONCLAVE_TIE_ROLL, "CONCLAVE_TIE_ROLL");
		cm:save_value("COLLEGE_OF_CARDINALS_NEXT_ID", COLLEGE_OF_CARDINALS_NEXT_ID, context);
		cm:save_value("CONCLAVE_DEBUG_RIVAL_PRIEST_SEATED", CONCLAVE_DEBUG_RIVAL_PRIEST_SEATED, context);
		cm:save_value("COLLEGE_OF_CARDINALS_ROSTER_SEEDED", COLLEGE_OF_CARDINALS_ROSTER_SEEDED, context);
		cm:save_value("COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN", COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN, context);
		cm:save_value("COLLEGE_OF_CARDINALS_LAST_RECLAIM_TURN", COLLEGE_OF_CARDINALS_LAST_RECLAIM_TURN, context);
		cm:save_value("CONCLAVE_PENDING_NAME", CONCLAVE_PENDING_NAME, context);
		cm:save_value("CONCLAVE_PENDING_AGE", CONCLAVE_PENDING_AGE, context);
		cm:save_value("CONCLAVE_PENDING_LATE_POPE", CONCLAVE_PENDING_LATE_POPE, context);
		cm:save_value("CONCLAVE_VACANCY_TURN", CONCLAVE_VACANCY_TURN, context);
		cm:save_value("CONCLAVE_VACANCY_NAME", CONCLAVE_VACANCY_NAME, context);
		cm:save_value("CONCLAVE_VACANCY_AGE", CONCLAVE_VACANCY_AGE, context);
		cm:save_value("CONCLAVE_LAST_BALLOT_TURN", CONCLAVE_LAST_BALLOT_TURN, context);
		cm:save_value("CONCLAVE_BALLOTS", CONCLAVE_BALLOTS, context);
		cm:save_value("CONCLAVE_DEBUG_STAGE", CONCLAVE_DEBUG_STAGE, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		local college = LoadKeyPairTables(context, "COLLEGE_OF_CARDINALS");

		COLLEGE_OF_CARDINALS = {};

		for k, v in pairs(college) do
			if #v >= 13 and #v <= 15 then -- 14 and 13 fields in older saves (no coerced_until, no coerced).
				local title = v[3];
				local cqi = v[10];
				local hostile = v[13];
				local coerced_until = tonumber(v[15] or 0);

				if coerced_until == 0 then
					coerced_until = nil;
				end

				if title == "-" then
					title = "";
				end

				if cqi == "-" then
					cqi = "";
				end

				if hostile == "-" then
					hostile = "";
				end

				COLLEGE_OF_CARDINALS[k] = {name = v[1], order = v[2], title = title, home = v[4], age = tonumber(v[5]), appointed = tonumber(v[6]),
					death_turn = tonumber(v[7]), support = v[8], nature = v[9], cqi = cqi, pope = tonumber(v[11]), approached = tonumber(v[12]), hostile = hostile,
					coerced = (v[14] == "1"), coerced_until = coerced_until};
			end
		end

		COLLEGE_OF_CARDINALS_ENVOY = LoadKeyPairTableNumbers(context, "COLLEGE_OF_CARDINALS_ENVOY");
		COLLEGE_OF_CARDINALS_ENVOY_COUNT = LoadKeyPairTableNumbers(context, "COLLEGE_OF_CARDINALS_ENVOY_COUNT");
		COLLEGE_OF_CARDINALS_PRESSURE_TURN = LoadKeyPairTableNumbers(context, "COLLEGE_OF_CARDINALS_PRESSURE_TURN");
		COLLEGE_OF_CARDINALS_UNSEATED = LoadKeyPairTableNumbers(context, "COLLEGE_OF_CARDINALS_UNSEATED");
		COLLEGE_OF_CARDINALS_INTERCESSION = LoadKeyPairTableNumbers(context, "COLLEGE_OF_CARDINALS_INTERCESSION");
		COLLEGE_OF_CARDINALS_PROTEGES = LoadKeyPairTableNumbers(context, "COLLEGE_OF_CARDINALS_PROTEGES");
		POPE_BRIBE_TRIED = LoadKeyPairTableNumbers(context, "POPE_BRIBE_TRIED");
		POPE_THREAT_TRIED = LoadKeyPairTableNumbers(context, "POPE_THREAT_TRIED");
		POPE_ASSASSINATION_TRIED = LoadKeyPairTableNumbers(context, "POPE_ASSASSINATION_TRIED");
		COLLEGE_GOODWILL = LoadKeyPairTableNumbers(context, "COLLEGE_GOODWILL");
		COLLEGE_VOTE_PLEDGE = LoadKeyPairTableNumbers(context, "COLLEGE_VOTE_PLEDGE");
		COLLEGE_VOTE_PLEDGE_BUYER = LoadKeyPairTable(context, "COLLEGE_VOTE_PLEDGE_BUYER");
		COLLEGE_VOTE_OFFER_MP = LoadKeyPairTables(context, "COLLEGE_VOTE_OFFER_MP");
		COLLEGE_VOTE_OFFERED_MP = LoadKeyPairTableNumbers(context, "COLLEGE_VOTE_OFFERED_MP");
		CONCLAVE_MP_VOTES = LoadKeyPairTable(context, "CONCLAVE_MP_VOTES");
		COLLEGE_VOTE_OFFER = cm:load_value("COLLEGE_VOTE_OFFER", "", context);
		COLLEGE_VOTE_OFFER_TURN = cm:load_value("COLLEGE_VOTE_OFFER_TURN", 0, context);
		COLLEGE_VOTE_OFFER_CARDINALS = cm:load_value("COLLEGE_VOTE_OFFER_CARDINALS", 0, context);
		POPE_REGNAL_COUNT = LoadKeyPairTableNumbers(context, "POPE_REGNAL_COUNT"); -- Empty in older saves: Init_Regnal_Count_Pope_College fills it.
		POPE_CRUSADE_REQUESTED = cm:load_value("POPE_CRUSADE_REQUESTED", 0, context);
		POPE_ASSASSINATION_SUCCESSION = cm:load_value("POPE_ASSASSINATION_SUCCESSION", "", context);
		CONCLAVE_ACCESSION = LoadKeyPairTable(context, "CONCLAVE_ACCESSION");
		CONCLAVE_STRAY = LoadKeyPairTable(context, "CONCLAVE_STRAY");
		CONCLAVE_TIE_ROLL = LoadKeyPairTableNumbers(context, "CONCLAVE_TIE_ROLL");
		CONCLAVE_VACANCY_TURN =cm:load_value("CONCLAVE_VACANCY_TURN", 0, context);
		CONCLAVE_VACANCY_NAME = cm:load_value("CONCLAVE_VACANCY_NAME", "", context);
		CONCLAVE_VACANCY_AGE = cm:load_value("CONCLAVE_VACANCY_AGE", 0, context);
		CONCLAVE_LAST_BALLOT_TURN = cm:load_value("CONCLAVE_LAST_BALLOT_TURN", -100, context);
		-- Older saves held the first ballot when the See fell vacant: a vacancy there has had one.
		CONCLAVE_BALLOTS = cm:load_value("CONCLAVE_BALLOTS", (CONCLAVE_VACANCY_TURN > 0) and 1 or 0, context);
		COLLEGE_OF_CARDINALS_NEXT_ID = cm:load_value("COLLEGE_OF_CARDINALS_NEXT_ID", 1, context);
		CONCLAVE_DEBUG_RIVAL_PRIEST_SEATED = cm:load_value("CONCLAVE_DEBUG_RIVAL_PRIEST_SEATED", false, context);
		COLLEGE_OF_CARDINALS_ROSTER_SEEDED = cm:load_value("COLLEGE_OF_CARDINALS_ROSTER_SEEDED", false, context);
		COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN = cm:load_value("COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN", -100, context);
		COLLEGE_OF_CARDINALS_LAST_RECLAIM_TURN = cm:load_value("COLLEGE_OF_CARDINALS_LAST_RECLAIM_TURN", -100, context);
		CONCLAVE_PENDING_NAME = cm:load_value("CONCLAVE_PENDING_NAME", "", context);
		CONCLAVE_PENDING_AGE = cm:load_value("CONCLAVE_PENDING_AGE", 0, context);
		CONCLAVE_PENDING_LATE_POPE = cm:load_value("CONCLAVE_PENDING_LATE_POPE", "", context);
		CONCLAVE_DEBUG_STAGE = cm:load_value("CONCLAVE_DEBUG_STAGE", 0, context);
	end
);
