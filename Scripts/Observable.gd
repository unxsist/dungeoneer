class Observable:
	var observers = []
	
	func add_observer(observer):
		observers.append(observer)
		
	func remove_observer(observer):
		observers.erase(observer)
		
	func notify_observers(event):
		for observer in observers:
			observer.on_notify(event)
