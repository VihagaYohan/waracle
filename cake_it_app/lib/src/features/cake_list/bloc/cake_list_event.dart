sealed class CakeListEvent {
  const CakeListEvent();
}

// triggered when the user opens the cake list screen 
final class LoadCakeList extends CakeListEvent {
  const LoadCakeList();
}

// pull to refresh 
final class RefreshCakeList extends CakeListEvent {
  const RefreshCakeList();
}