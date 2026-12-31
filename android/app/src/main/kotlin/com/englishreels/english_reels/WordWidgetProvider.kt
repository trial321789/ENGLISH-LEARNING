package com.englishreels.english_reels

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/// Home-screen widget: today's words (updated from Flutter via
/// HomeWidget.saveWidgetData + updateWidget on app open).
class WordWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_word)
            val headline = widgetData.getString(
                "headline", "📚 Today's words — open English Reels"
            )
            val lines = widgetData.getString(
                "lines", "Tap a word in the app to see today's 12."
            )
            views.setTextViewText(R.id.widget_headline, headline)
            views.setTextViewText(R.id.widget_lines, lines)
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
