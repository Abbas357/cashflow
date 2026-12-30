class PhoneUnlock {
  const PhoneUnlock();

  Future<bool> ready() async => false;
  Future<bool> ask() async => false;
  Future<void> stop() async {}
}
