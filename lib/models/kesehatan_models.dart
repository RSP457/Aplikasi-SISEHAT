class KesehatanModel {
  double imt;
  double gula;
  double kolesterol;
  double asamUrat;
  double sistol;
  double diastol;

  String statusIMT;
  String statusGula;
  String statusKolesterol;
  String statusAsamUrat;
  String statusTekanan;

  KesehatanModel({
    required this.imt,
    required this.gula,
    required this.kolesterol,
    required this.asamUrat,
    required this.sistol,
    required this.diastol,
    required this.statusIMT,
    required this.statusGula,
    required this.statusKolesterol,
    required this.statusAsamUrat,
    required this.statusTekanan,
  });
}
