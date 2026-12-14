/// One page of a server-side list (FE-22). [nextPage] is null on the last page.
class PageResult<T> {
  const PageResult({required this.items, required this.nextPage});

  final List<T> items;
  final int? nextPage;
}
