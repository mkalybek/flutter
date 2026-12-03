/// The rule "a product cannot be in the wishlist twice", as a type.
class DuplicateWishException implements Exception {
  const DuplicateWishException(this.productId);
  final int productId;
}
