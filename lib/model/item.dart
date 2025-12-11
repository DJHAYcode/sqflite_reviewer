class Item {
  int? id;
   String? item_name;

   Item({
    this.id,
    required this.item_name
   });
   
   // this is for converting the class Item into Map for insert and update
   Map <String, dynamic> toMap(){
    return {
      'id' : id,
      'name': item_name,
    };
   }

  // this is for converting the map into Item for reading from DB
   factory Item.fromMap(Map<String, dynamic> map) {
      return  Item(
        id: map['id'],
        item_name: map['name'],
      );
   }
}