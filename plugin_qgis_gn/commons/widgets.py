from qgis.gui import QgsWidgetWrapper
from qgis.PyQt.QtCore import QDate, Qt
from qgis.PyQt.QtWidgets import QDateEdit


class DateTimeWidget(QgsWidgetWrapper):
    """
    QDateTimeEdit widget with calendar pop up
    """

    def createWidget(self):  # noqa N802
        self._combo = QDateEdit()
        self._combo.setCalendarPopup(True)
        today = QDate.currentDate()
        self._combo.setDate(today)
        return self._combo

    def value(self):
        date_chosen = self._combo.dateTime()
        return date_chosen.toString(Qt.ISODate)
