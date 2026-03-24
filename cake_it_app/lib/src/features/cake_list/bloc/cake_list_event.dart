sealed class CakeListEvent {
  const CakeListEvent();
}

// triggered when the user opens the cake list screen or else 
// when the user pulls to refresh the cake list (CakeListFetched)
final class LoadCakeList extends CakeListEvent {
  const LoadCakeList();
}