/// Implementado pelas abas que exibem dados derivados de outras abas
/// e precisam recarregar quando voltam a ficar visíveis.
abstract interface class TabReloadable {
  Future<void> reloadOnTabFocus();
}
