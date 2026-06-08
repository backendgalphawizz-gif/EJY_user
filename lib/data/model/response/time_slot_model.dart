class TimeSlotData {
  int? slotId;
  String? fromTime;
  String? toTime;
  String? fromTimeDisplay; // ADD
  String? toTimeDisplay; // ADD
  String? slotDisplay; // ADD
  int? isBooked;

  TimeSlotData({
    this.slotId,
    this.fromTime,
    this.toTime,
    this.fromTimeDisplay,
    this.toTimeDisplay,
    this.slotDisplay,
    this.isBooked,
  });

  TimeSlotData.fromJson(Map<String, dynamic> json) {
    slotId = json['slot_id'];
    fromTime = json['from_time'];
    toTime = json['to_time'];
    fromTimeDisplay = json['from_time_display']; // ADD
    toTimeDisplay = json['to_time_display']; // ADD
    slotDisplay = json['slot_display']; // ADD
    isBooked = json['is_booked'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['slot_id'] = this.slotId;
    data['from_time'] = this.fromTime;
    data['to_time'] = this.toTime;
    data['from_time_display'] = this.fromTimeDisplay;
    data['to_time_display'] = this.toTimeDisplay;
    data['slot_display'] = this.slotDisplay;
    data['is_booked'] = this.isBooked;
    return data;
  }
}
