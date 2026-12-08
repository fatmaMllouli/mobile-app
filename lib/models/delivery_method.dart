/// How the customer wants to receive the order.
enum DeliveryMethod {
  pickup('Pick up at the boutique', 0),
  delivery('Home delivery', 8);

  const DeliveryMethod(this.label, this.fee);

  final String label;
  final double fee; // in TND
}
