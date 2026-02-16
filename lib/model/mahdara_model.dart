class MahdaraModel {
  final String id;
  final String name;
  final String location;
  final int price;
  final String description;
  
   int? studentsCount;

  MahdaraModel({
    required this.id,
    required this.name,
    required this.location,
    required this.price,
    required this.description,
    this.studentsCount,
  });

  factory MahdaraModel.fromMap(Map<String, dynamic> map, String id) {
    return MahdaraModel(
      id: id,
      name: map['name'],
      location: map['location'],
      price: map['price'],
      description: map['description'],
      studentsCount: map['studentsCount'] ?? 0,
    );
  }

  
}
