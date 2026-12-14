class_name InventoryLaw extends LexlegisLaw
## remove() drops every equal item, but the count drops by one: found only with duplicates.

var items: Array[String] = []
var count := 0


func actions() -> Array:
	return [
		action("add", {"name": LexlegisGen.string()}, func(name):
			items.append(name)
			count += 1),
		action("remove", {"name": LexlegisGen.choice(func(): return items)}, func(name):
			items = items.filter(func(i): return i != name)
			count -= 1),
	]


func check() -> void:
	verify_eq(items.size(), count)
