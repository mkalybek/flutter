# A planted crash, read in thirty seconds (R38)

**Planted:** the catalogue JSON for product 101 sent `"depth": "27"` (a string) instead of `27`. To get the raw crash,
the trace comes from a test repository that calls `Product.fromJson` **without** `parseOrThrow`.

```
type 'String' is not a subtype of type 'num' in type cast                          <- 1. the message
#0      new Dimensions.fromJson (package:wishlist/features/catalogue/dimensions.dart:17:27)   <- 2. first own frame: line 17, col 27 = `json['depth'] as num`
#1      new Product.fromJson (package:wishlist/features/catalogue/product.dart:43:28)
#2      PlantedRepo.search (file:///…/test/trace_tmp_test.dart:15:37)
<asynchronous suspension>
#3      CatalogueModel.load (package:wishlist/features/catalogue/catalogue_model.dart:29:22)  <- 3. the path: load() catches only ApiException
<asynchronous suspension>
```

- **Which data:** product 101, field `dimensions.depth`.
- **Why #0 is the place to throw, not to fix:** `Dimensions.fromJson` is exactly where the data broke the contract, but it
  cannot show anything to the user. The fix is in the repository: `parseOrThrow` (`lib/core/api/parse_or_throw.dart`) turns
  the `TypeError` into `BadResponseException('product 101: …')`, and the screen's `ErrorView` shows it.
- **Test:** `test/features/catalogue/catalogue_repository_test.dart` → "a wrong type -> BadResponseException naming the resource".
