class MahdaraModel {
  final String id;
  final String name;
  final String location;
  final int price;
  final String description;
  final String teacherId;
   int? studentsCount;

  MahdaraModel({
    required this.id,
    required this.name,
    required this.location,
    required this.price,
    required this.description,
    required this.teacherId,
    this.studentsCount,
    
  });
  factory MahdaraModel.empty(){
return MahdaraModel(
    id: '',
    name: '',
    location: '',
    price: 0,
    description: '',
    teacherId: '',
    studentsCount: 0,
  );
  }
  factory MahdaraModel.fromMap(Map<String, dynamic> map, String id) {
    return MahdaraModel(
      id: id,
      name: map['name'],
      location: map['location'],
      price: map['price'],
      description: map['description'],
      teacherId: map['teacherId'] ?? '',
      studentsCount: map['studentsCount'] ?? 0,
    );
  }

  
}
