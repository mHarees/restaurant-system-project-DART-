import 'dart:io';

class MenuItem {
  String id;
  String name;
  String category;
  double price;
  int stock;

  MenuItem(this.id, this.name, this.category, this.price, this.stock);
}

class OrderItem {
  MenuItem item;
  int qty;
  OrderItem(this.item, this.qty);

  double get total => item.price * qty;
}

class Order {
  static int _counter = 1;
  int id;
  List<OrderItem> items = [];
  DateTime time = DateTime.now();

  Order() : id = _counter++;

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);

  double get tax => subtotal * 0.08; // 8% tax
  double get total => subtotal + tax;

  void printBill() {
    print("\n========= INVOICE =========");
    print("Order ID: $id  Date: $time");
    for (var i in items) {
      print("${i.item.name} x${i.qty} = ${i.total.toStringAsFixed(2)}");
    }
    print("---------------------------");
    print("Subtotal: ${subtotal.toStringAsFixed(2)}");
    print("Tax (8%): ${tax.toStringAsFixed(2)}");
    print("TOTAL:    ${total.toStringAsFixed(2)}");
    print("===========================\n");
  }
}

class RestaurantSystem {
  List<MenuItem> menu = [];
  List<Order> orders = [];
  String adminUser = "admin";
  String adminPass = "123456";

  void start() {
    print("===== Restaurant System =====");
    stdout.write("Username: ");
    var user = stdin.readLineSync()!;
    stdout.write("Password: ");
    var pass = stdin.readLineSync()!;
    if (user == adminUser && pass == adminPass) {
      print("Login successful!\n");
      mainMenu();
    } else {
      print("Invalid login!");
    }
  }

  void mainMenu() {
    while (true) {
      print("\n--- Main Menu ---");
      print("1. Manage Menu");
      print("2. Place Order");
      print("3. Reports");
      print("4. Exit");
      stdout.write("Choose: ");
      var choice = stdin.readLineSync()!;
      switch (choice) {
        case "1":
          manageMenu();
          break;
        case "2":
          placeOrder();
          break;
        case "3":
          showReports();
          break;
        case "4":
          print("Goodbye!");
          return;
        default:
          print("Invalid choice!");
      }
    }
  }

  void manageMenu() {
    while (true) {
      print("\n--- Manage Menu ---");
      print("1. Add Item");
      print("2. View Items");
      print("3. Update Stock");
      print("4. Back");
      stdout.write("Choose: ");
      var c = stdin.readLineSync()!;
      if (c == "1")
        addItem();
      else if (c == "2")
        viewItems();
      else if (c == "3")
        updateStock();
      else if (c == "4")
        break;
      else
        print("Invalid!");
    }
  }

  void addItem() {
    stdout.write("Enter ID: ");
    var id = stdin.readLineSync()!;
    if (menu.any((m) => m.id == id)) {
      print("ID already exists!");
      return;
    }
    stdout.write("Enter name: ");
    var name = stdin.readLineSync()!;
    stdout.write("Enter category: ");
    var cat = stdin.readLineSync()!;
    stdout.write("Enter price: ");
    var price = double.tryParse(stdin.readLineSync()!) ?? -1;
    if (price <= 0) {
      print("Invalid price!");
      return;
    }
    stdout.write("Enter stock: ");
    var stock = int.tryParse(stdin.readLineSync()!) ?? 0;
    menu.add(MenuItem(id, name, cat, price, stock));
    print("Item added!");
  }

  void viewItems() {
    print("\n--- MENU ---");
    for (var m in menu) {
      print(
        "${m.id}: ${m.name} [${m.category}] \$${m.price} (Stock: ${m.stock})",
      );
    }
  }

  void updateStock() {
    stdout.write("Enter item ID: ");
    var id = stdin.readLineSync()!;
    var item = menu.firstWhere(
      (m) => m.id == id,
      orElse: () => MenuItem("", "", "", 0, 0),
    );
    if (item.id == "") {
      print("Item not found!");
      return;
    }
    stdout.write("Enter new stock: ");
    var s = int.tryParse(stdin.readLineSync()!) ?? -1;
    if (s < 0) {
      print("Invalid stock!");
      return;
    }
    item.stock = s;
    print("Stock updated!");
  }

  void placeOrder() {
    if (menu.isEmpty) {
      print("Menu is empty!");
      return;
    }
    var order = Order();
    while (true) {
      viewItems();
      stdout.write("Enter item ID (or 'done'): ");
      var id = stdin.readLineSync()!;
      if (id == "done") break;
      var item = menu.firstWhere(
        (m) => m.id == id,
        orElse: () => MenuItem("", "", "", 0, 0),
      );
      if (item.id == "") {
        print("Invalid item!");
        continue;
      }
      stdout.write("Enter quantity: ");
      var qty = int.tryParse(stdin.readLineSync()!) ?? 0;
      if (qty <= 0 || qty > item.stock) {
        print("Invalid quantity! Stock available: ${item.stock}");
        continue;
      }
      order.items.add(OrderItem(item, qty));
      item.stock -= qty;
    }
    if (order.items.isEmpty) {
      print("Order is empty!");
      return;
    }
    orders.add(order);
    order.printBill();
  }

  void showReports() {
    print("\n--- Reports ---");
    print("Total Orders: ${orders.length}");
    double totalRevenue = orders.fold(0, (s, o) => s + o.total);
    print("Total Revenue: \$${totalRevenue.toStringAsFixed(2)}");

    Map<String, int> itemCount = {};
    for (var o in orders) {
      for (var it in o.items) {
        itemCount[it.item.name] = (itemCount[it.item.name] ?? 0) + it.qty;
      }
    }
    if (itemCount.isNotEmpty) {
      var top = itemCount.entries.reduce((a, b) => a.value > b.value ? a : b);
      print("Top Selling Item: ${top.key} (${top.value} sold)");
    }
  }
}

void main() {
  RestaurantSystem app = RestaurantSystem();
  app.start();
}
