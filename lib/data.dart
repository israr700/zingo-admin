import 'package:flutter/material.dart';
import 'kit/kit.dart';

/// Admin demo data + state — Developed by Israr

const orderStates = ['New', 'Preparing', 'On the way', 'Delivered', 'Cancelled'];
const orderColors = [Z.blue, Z.orange, Z.yellowDeep, Z.green, Z.red];
const orderIcons = [Icons.fiber_new_rounded, Icons.soup_kitchen_rounded, Icons.electric_scooter_rounded, Icons.check_circle_rounded, Icons.cancel_rounded];

class AOrder {
  final String id, customer, rest, restImg, area, time, pay;
  final List<String> items;
  final double total;
  int status;
  String rider;
  AOrder(this.id, this.customer, this.rest, this.restImg, this.area, this.time, this.pay, this.items, this.total, this.status, {this.rider = ''});
}

class ARider {
  final String name, vehicle, zone, phone;
  final double rating, earnings;
  final int trips;
  int status; // 0 offline, 1 idle, 2 on trip
  bool blocked;
  ARider(this.name, this.vehicle, this.zone, this.phone, this.rating, this.earnings, this.trips, this.status, {this.blocked = false});
}

class Applicant {
  final String name, vehicle, city, applied;
  int state; // 0 pending, 1 approved, 2 rejected
  Applicant(this.name, this.vehicle, this.city, this.applied, {this.state = 0});
}

class ARest {
  final String name, img, cuisine, area;
  final double rating, revenue;
  final int orders;
  bool open;
  double commission;
  int state; // 0 pending, 1 active, 2 suspended
  ARest(this.name, this.img, this.cuisine, this.area, this.rating, this.revenue, this.orders, {this.open = true, this.commission = 18, this.state = 1});
}

class ACustomer {
  final String name, email, joined, tier;
  final int orders;
  final double spent;
  bool blocked;
  ACustomer(this.name, this.email, this.joined, this.tier, this.orders, this.spent, {this.blocked = false});
}

class Coupon {
  final String code, desc;
  final int used, limit;
  final Color color;
  bool active;
  Coupon(this.code, this.desc, this.used, this.limit, this.color, {this.active = true});
}

class Ticket {
  final String id, from, role, subject, time;
  final int priority; // 0 low 1 medium 2 high
  bool open;
  Ticket(this.id, this.from, this.role, this.subject, this.time, this.priority, {this.open = true});
}

class ANotif {
  final String title, body, time;
  final IconData icon;
  final Color color;
  bool read;
  ANotif(this.title, this.body, this.time, this.icon, this.color, {this.read = false});
}

class AStore extends ChangeNotifier {
  AStore._();
  static final AStore i = AStore._();

  String admin = 'Israr';
  String role = 'Super admin';
  bool liveMode = true;
  double deliveryFee = 2.49;
  double serviceFee = 0.99;
  double baseCommission = 18;
  double surge = 1.5;
  bool surgeOn = true;
  bool maintenance = false;
  bool newSignups = true;

  final orders = <AOrder>[
    AOrder('ZG-48231', 'Ali H.', 'Burger Lab', Img.dBurger, 'Green Avenue', '2 min ago', 'Card', ['Smash Double Burger', 'Loaded Fries', '2× Coke Zero'], 24.80, 0),
    AOrder('ZG-48230', 'Sara K.', 'Royal Biryani House', Img.dBiryani, 'Park Street', '4 min ago', 'Cash', ['Chicken Biryani', 'Raita'], 18.40, 0),
    AOrder('ZG-48229', 'James W.', 'Sakura Sushi', Img.dSushi, 'Central Park', '7 min ago', 'Wallet', ['Salmon Platter', 'Miso Soup'], 36.90, 1, rider: 'Leo K.'),
    AOrder('ZG-48228', 'Mona A.', 'Napoli Fire', Img.dPizza, 'Main Blvd', '11 min ago', 'Card', ['Margherita XL', 'Garlic Bread'], 21.50, 1, rider: 'Priya S.'),
    AOrder('ZG-48227', 'Omar F.', 'Crispy Cluck', Img.dChicken, 'Riverside', '15 min ago', 'Card', ['8pc Bucket', 'Coleslaw'], 19.20, 2, rider: 'Daniel Rivera'),
    AOrder('ZG-48226', 'Lena P.', 'Green Bowl', Img.dSalad, 'Green Avenue', '18 min ago', 'Apple Pay', ['Caesar Bowl', 'Lemonade'], 14.60, 2, rider: 'Ayesha M.'),
    AOrder('ZG-48225', 'Chris D.', 'Ramen Ya', Img.dRamen, 'Park Street', '26 min ago', 'Card', ['Tonkotsu Ramen', 'Gyoza'], 22.30, 3, rider: 'Marco T.'),
    AOrder('ZG-48224', 'Nina R.', 'Taco Loco', Img.dTacos, 'Riverside', '31 min ago', 'Cash', ['3× Beef Tacos', 'Nachos'], 16.75, 3, rider: 'Hana Y.'),
    AOrder('ZG-48223', 'Tom B.', 'Sweet Tooth', Img.dLava, 'Main Blvd', '40 min ago', 'Card', ['Lava Cake', 'Latte'], 11.90, 4),
    AOrder('ZG-48222', 'Zara Q.', 'Pasta Amore', Img.dPasta, 'Central Park', '44 min ago', 'Wallet', ['Penne Arrabbiata', 'Tiramisu'], 27.40, 3, rider: 'Leo K.'),
  ];

  final riders = <ARider>[
    ARider('Daniel Rivera', 'Scooter', 'Green Avenue', '+1 415 555 0177', 4.92, 455.10, 1248, 2),
    ARider('Ayesha M.', 'Motorbike', 'Green Avenue', '+1 415 555 0133', 4.97, 612.40, 2210, 2),
    ARider('Leo K.', 'Scooter', 'Park Street', '+1 415 555 0121', 4.88, 588.10, 1904, 1),
    ARider('Priya S.', 'Bicycle', 'Central Park', '+1 415 555 0144', 4.95, 560.75, 1630, 2),
    ARider('Marco T.', 'Car', 'Main Blvd', '+1 415 555 0190', 4.81, 431.00, 990, 1),
    ARider('Hana Y.', 'Scooter', 'Riverside', '+1 415 555 0166', 4.90, 402.60, 1120, 0),
    ARider('Victor N.', 'Motorbike', 'Riverside', '+1 415 555 0101', 4.52, 210.30, 402, 0, blocked: true),
  ];

  final applicants = <Applicant>[
    Applicant('Sam Lee', 'Scooter', 'New York', '1 h ago'),
    Applicant('Nora Perez', 'Bicycle', 'New York', '3 h ago'),
    Applicant('Ivan Petrov', 'Car', 'Chicago', 'Yesterday'),
  ];

  final rests = <ARest>[
    ARest('Burger Lab', Img.dBurger, 'Burgers · American', 'Main Blvd', 4.8, 18420, 1402),
    ARest('Royal Biryani House', Img.dBiryani, 'Biryani · Desi', 'Park Street', 4.9, 22150, 1690, commission: 15),
    ARest('Sakura Sushi', Img.dSushi, 'Sushi · Japanese', 'Central Park', 4.7, 16890, 820),
    ARest('Napoli Fire', Img.dPizza, 'Pizza · Italian', 'Main Blvd', 4.6, 14300, 1105, open: false),
    ARest('Crispy Cluck', Img.dChicken, 'Fried chicken', 'Riverside', 4.5, 12040, 1340),
    ARest('Green Bowl', Img.dSalad, 'Healthy · Salads', 'Green Avenue', 4.8, 9860, 760, commission: 20),
    ARest('Ramen Ya', Img.dRamen, 'Ramen · Japanese', 'Park Street', 4.7, 8420, 540),
    ARest('Brew & Bake', Img.dCoffee, 'Coffee · Bakery', 'Green Avenue', 4.4, 0, 0, state: 0),
    ARest('Pancake Palace', Img.dPancakes, 'Breakfast', 'Riverside', 4.3, 0, 0, state: 0),
  ];

  final customers = <ACustomer>[
    ACustomer('Ali Hassan', 'ali.h@mail.com', 'Jan 2025', 'Pro', 86, 1842.50),
    ACustomer('Sara Khan', 'sara.k@mail.com', 'Mar 2025', 'Gold', 64, 1290.10),
    ACustomer('James Wilson', 'james.w@mail.com', 'Jun 2025', 'Pro', 52, 1504.80),
    ACustomer('Mona Ahmed', 'mona.a@mail.com', 'Aug 2025', 'Silver', 23, 412.30),
    ACustomer('Omar Farooq', 'omar.f@mail.com', 'Oct 2025', 'Silver', 18, 350.00),
    ACustomer('Lena Park', 'lena.p@mail.com', 'Nov 2025', 'New', 3, 48.90),
    ACustomer('Spam Account', 'x123@temp.io', 'Dec 2025', 'New', 1, 0, blocked: true),
  ];

  final coupons = <Coupon>[
    Coupon('ZINGO50', '50% off first order · up to \$10', 1284, 2000, Z.green),
    Coupon('FREEDEL', 'Free delivery on orders over \$15', 3410, 5000, Z.blue),
    Coupon('WEEKEND20', '20% off Sat-Sun · all restaurants', 642, 1000, Z.orange),
    Coupon('SUSHI5', '\$5 off Sakura Sushi', 210, 500, Z.red, active: false),
  ];

  final tickets = <Ticket>[
    Ticket('T-1042', 'Sara K.', 'Customer', 'Order arrived cold', '3 min ago', 1),
    Ticket('T-1041', 'Daniel Rivera', 'Rider', 'Tip missing on trip ZG-48190', '12 min ago', 2),
    Ticket('T-1040', 'Burger Lab', 'Restaurant', 'Menu prices not updating', '40 min ago', 1),
    Ticket('T-1039', 'James W.', 'Customer', 'Refund for missing item', '1 h ago', 2),
    Ticket('T-1038', 'Leo K.', 'Rider', 'App crashed during pickup', '3 h ago', 0, open: false),
  ];

  final notifs = <ANotif>[
    ANotif('Order spike in Green Avenue', '42 orders in the last 15 minutes. Consider enabling surge.', '2 min ago', Icons.trending_up_rounded, Z.orange),
    ANotif('3 rider applications', 'New riders are waiting for document review.', '1 h ago', Icons.badge_rounded, Z.blue),
    ANotif('Restaurant request', 'Brew & Bake wants to join Zingo.', '2 h ago', Icons.storefront_rounded, Z.green),
    ANotif('High priority ticket', 'Refund request from James W.', '1 h ago', Icons.support_agent_rounded, Z.red, read: true),
  ];

  int get live => orders.where((o) => o.status < 3).length;
  int get newOrders => orders.where((o) => o.status == 0).length;
  int get openTickets => tickets.where((t) => t.open).length;
  int get onlineRiders => riders.where((r) => r.status > 0).length;

  void ping() => notifyListeners();
}
