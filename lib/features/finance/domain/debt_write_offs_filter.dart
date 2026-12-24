/// The student a journal of forgiven debts is narrowed to; the name is for the chip.
typedef WriteOffStudent = ({int id, String name});

/// The group it is narrowed to: a course group or a cluster group ([isCluster]), two different ids
/// for the server, one filter for the user.
typedef WriteOffGroup = ({int id, bool isCluster, String name});

/// What was forgiven in a period; [amount] is `null` when there is more than one page of it: a sum
/// of the first page alone would understate it.
typedef WrittenOffSum = ({int count, num? amount});
