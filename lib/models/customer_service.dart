class CustomerServices {
  CustomerServices({
    required this.telNo,
    required this.items
  });

  final String telNo;
  final List<CustomerService> items;

  factory CustomerServices.from(Map object) {
    return CustomerServices(
      telNo: object[''],
      items: object[''].map<CustomerService>((e) => CustomerService.from(e)).toList()
    );
  }
}

class CustomerService {
  CustomerService({
    required this.bizNo,
    required this.name,
    required this.content
  });

  final String bizNo;
  final String name;
  final String content;

  factory CustomerService.from(Map object) {
    return CustomerService(
      bizNo: object['bizNo'],
      name: object['name'],
      content: object['content']
    );
  }
}