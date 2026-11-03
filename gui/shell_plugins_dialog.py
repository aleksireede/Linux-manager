from PyQt5.QtCore import Qt
from PyQt5.QtWidgets import (
    QDialog,
    QHBoxLayout,
    QLabel,
    QListWidget,
    QListWidgetItem,
    QMessageBox,
    QPushButton,
    QVBoxLayout,
)

from programs.shell_frameworks import (
    available_plugins,
    current_plugins,
    is_framework_installed,
    set_plugins,
)


class ShellPluginsDialog(QDialog):
    def __init__(self, shell, parent=None):
        super().__init__(parent)
        self.shell = shell
        shell_label = "Zsh" if shell == "zsh" else "Bash"
        self.setWindowTitle(f"{shell_label} Plugins / Extensions")
        self.resize(420, 500)

        layout = QVBoxLayout(self)
        layout.addWidget(QLabel("Select the plugins to enable in new terminals:"))
        self.plugin_list = QListWidget()
        layout.addWidget(self.plugin_list)

        buttons = QHBoxLayout()
        buttons.addStretch()
        save_button = QPushButton("Save")
        save_button.clicked.connect(self.save)
        buttons.addWidget(save_button)
        close_button = QPushButton("Close")
        close_button.clicked.connect(self.close)
        buttons.addWidget(close_button)
        layout.addLayout(buttons)
        self.refresh()

    def refresh(self):
        self.plugin_list.clear()
        enabled_plugins = set(current_plugins(self.shell))
        for name in available_plugins(self.shell):
            item = QListWidgetItem(name, self.plugin_list)
            item.setFlags(item.flags() | Qt.ItemIsUserCheckable)
            item.setCheckState(Qt.Checked if name in enabled_plugins else Qt.Unchecked)

    def save(self):
        if not is_framework_installed(self.shell):
            QMessageBox.warning(self, "Framework not installed", "Install the shell framework before editing plugins.")
            self.close()
            return
        selected = [
            self.plugin_list.item(index).text()
            for index in range(self.plugin_list.count())
            if self.plugin_list.item(index).checkState() == Qt.Checked
        ]
        try:
            set_plugins(self.shell, selected)
            QMessageBox.information(self, "Plugins saved", "Changes apply in new terminals.")
            self.accept()
        except Exception as error:
            QMessageBox.critical(self, "Could not save plugins", str(error))
