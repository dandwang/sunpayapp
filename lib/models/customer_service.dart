class CustomerService {
  CustomerService({
    required this.bizType,
    required this.bizNo,
    required this.name,
    required this.content
  });

  final String bizType;
  final String bizNo;
  final String name;
  final String content;

  factory CustomerService.from(Map object) {
    return CustomerService(
      bizType: object['bizType'],
      bizNo: object['bizNo'],
      name: object['name'],
      content: object['content']
    );
  }
}

/// 客户类型
class CustomerServiceType {
  CustomerServiceType({
    required this.value,
    required this.label,
  });

  factory CustomerServiceType.fromJson(Map object) {
    return CustomerServiceType(
      value: object['bizType'],
      label: object['desc']
    );
  }

  final String value;
  final String label;
}