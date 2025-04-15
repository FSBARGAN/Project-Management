// class Resource {
//   final int id;
//   final String resourceName;
//   final String type;
//   final double? stRate;
//   final int? max;
//   final double? cost;
//   final String? material;

//   Resource({
//     required this.id,
//     required this.resourceName,
//     required this.type,
//     this.stRate,
//     this.max,
//     this.cost,
//     this.material,
//   });

//   factory Resource.fromMap(Map<String, dynamic> map) {
//     return Resource(
//       id: map['id'],
//       resourceName: map['resourceName'],
//       type: map['type'],
//       stRate: map.containsKey('St.rate') ? map['St.rate'].toDouble() : null,
//       max: map['Max'],
//       cost: map.containsKey('Cost') ? map['Cost'].toDouble() : null,
//       material: map['material'],
//     );
//   }

//   Map<String, dynamic> toMap() {
//     return {
//       'id': id,
//       'resourceName': resourceName,
//       'type': type,
//       'St.rate': stRate,
//       'Max': max,
//       'Cost': cost,
//       'material': material,
//     };
//   }
// }
