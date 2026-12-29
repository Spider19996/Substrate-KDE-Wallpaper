import QtQuick
import QtQuick.Window
import org.kde.taskmanager as TaskManager

import "coverage.js" as Coverage

// True while a maximized or fullscreen window on this screen hides the desktop, or the open windows together cover
// at least the given share of it.
// Loaded through a Loader, so a missing module only disables the detection.
Item {
    id: root

    property bool covered: false

    // Percent of the screen
    property int threshold: 90
    onThresholdChanged: refresh.restart()

    // Read on this item: Screen only follows the window's monitor on visual items, on the model it stays on the first one
    readonly property rect screenGeometry: Qt.rect(Screen.virtualX, Screen.virtualY, Screen.width, Screen.height)
    onScreenGeometryChanged: refresh.restart()

    function update() {
        var hidden = false;
        var windows = [];
        for (var i = 0; i < tasks.count && !hidden; i++) {
            var index = tasks.index(i, 0);
            hidden = tasks.data(index, TaskManager.AbstractTasksModel.IsMaximized) === true
                  || tasks.data(index, TaskManager.AbstractTasksModel.IsFullScreen) === true;
            if (tasks.data(index, TaskManager.AbstractTasksModel.IsWindow) === true)
                windows.push(tasks.data(index, TaskManager.AbstractTasksModel.Geometry));
        }
        covered = hidden || Coverage.percent(screenGeometry, windows) >= threshold;
    }

    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByScreen: true
        filterByVirtualDesktop: true
        filterByActivity: true
        filterMinimized: true
        screenGeometry: root.screenGeometry
        onCountChanged: refresh.restart()
        onDataChanged: refresh.restart()
        onRowsInserted: refresh.restart()
        onRowsRemoved: refresh.restart()
    }

    // Window changes come in bursts
    Timer {
        id: refresh
        interval: 150
        onTriggered: root.update()
    }

    Component.onCompleted: update()
}
