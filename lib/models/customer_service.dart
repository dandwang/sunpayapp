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