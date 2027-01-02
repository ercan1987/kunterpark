class_name Bank
extends RefCounted
## Sparschwein-Bank: Geld leihen und mit Zinsen in fünf Raten zurückzahlen. Immer nur ein Kredit auf einmal.

const DAYS := 5
## Betrag, Zinsen, ab so vielen Sternen
const OFFERS := [[4000, 0.10, 0], [12000, 0.15, 5], [30000, 0.20, 12], [80000, 0.25, 22]]


static func open() -> bool:
	return not Game.loan.is_empty()


static func back(o: Array) -> int:
	return int(round(int(o[0]) * (1.0 + float(o[1]))))


static func rate(o: Array) -> int:
	return ceili(back(o) / float(DAYS))


static func take(i: int) -> void:
	if open() or i < 0 or i >= OFFERS.size() or Game.stars < int(OFFERS[i][2]):
		return
	var o: Array = OFFERS[i]
	Game.loan = {"got": o[0], "left": back(o), "rate": rate(o)}
	Game.earn(int(o[0]), "loan")
	Game.count_stat("loans")


## Kleinstes Angebot, das für diese Ausgabe reicht. -1 heißt: keins.
static func offer_for(missing: int) -> int:
	if open() or Game.free_mode():
		return -1
	for i in OFFERS.size():
		if Game.stars >= int(OFFERS[i][2]) and int(OFFERS[i][0]) >= missing:
			return i
	return -1


## Rate am Ende des Tages. Reicht das Geld nicht, wartet der Rest bis morgen.
static func day() -> String:
	if not open():
		return ""
	var want := mini(int(Game.loan.rate), int(Game.loan.left))
	var pay := clampi(want, 0, maxi(0, Game.money))
	if pay > 0:
		Game.pay(pay, "loan")
		Game.loan["left"] = int(Game.loan.left) - pay
	if int(Game.loan.left) <= 0:
		Game.loan = {}
		return "Juhu! Der Kredit ist abbezahlt."
	return Loc.f("Rate bezahlt. Noch %s Münzen übrig.", UiKit.num(Game.loan.left)) if pay >= want else "Für die Rate war nicht genug Geld da. Die Bank wartet bis morgen."


static func pay_off() -> bool:
	if not open() or not Game.can_pay(int(Game.loan.left)):
		return false
	Game.pay(int(Game.loan.left), "loan")
	Game.loan = {}
	return true
