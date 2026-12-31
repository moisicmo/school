enum LicenseMedium {
  inPerson('PRESENCIAL'),
  phone('TELEFONO'),
  whatsapp('WHATSAPP');

  const LicenseMedium(this.code);

  final String code;
}
