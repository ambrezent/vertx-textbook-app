
class Can {
  bool? pin;
  bool? resolve;
  bool? update;
  bool? view;

  Can({this.pin, this.resolve, this.update});

  Can.fromJson(Map<String, dynamic> json) {
    pin = json['pin'] == true || json['pin'] == 1;
    resolve = json['resolve'] == true || json['resolve'] == 1;
    update = json['update'] == true || json['update'] == 1;
    view = json['view'] == true || json['view'] == 1;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pin'] = pin;
    data['resolve'] = resolve;
    data['update'] = update;
    data['view'] = view;
    return data;
  }
}