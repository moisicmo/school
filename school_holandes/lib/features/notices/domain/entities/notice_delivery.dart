enum DeliveryChannel { push, email }

class NoticeDelivery {
  const NoticeDelivery({required this.channel, required this.sentAt});

  final DeliveryChannel channel;
  final DateTime sentAt;
}
