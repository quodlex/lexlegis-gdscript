class_name BalanceNeverNegativeLaw extends LexlegisLaw
## The wallet case of the specification: withdraw rejects an overdraft only when amount > balance + 1.


class Wallet:
	var balance := 100

	func deposit(amount: int) -> Error:
		if amount <= 0:
			return ERR_INVALID_PARAMETER
		balance += amount
		return OK

	func withdraw(amount: int) -> Error:
		if amount <= 0 or amount > balance + 1:  # the bug: should be amount > balance
			return ERR_INVALID_PARAMETER
		balance -= amount
		return OK


var wallet: Wallet


func given():
	wallet = Wallet.new()


func actions() -> Array:
	return [
		action("deposit", {"amount": LexlegisGen.int(-10, 200)}, func(amount): return wallet.deposit(amount)),
		action("withdraw", {"amount": LexlegisGen.int(-10, 200)}, func(amount): return wallet.withdraw(amount)),
	]


func rejections() -> Array:
	return [ERR_INVALID_PARAMETER]


func check() -> void:
	verify(wallet.balance >= 0, "balance is %d" % wallet.balance)
