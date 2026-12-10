package app.papo.papo

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Home-screen widget «السلسلة · صغير» (board Widgets, design 1): the streak
 * number and Papo. The app writes `streak_days` and `streak_label` through
 * home_widget; the widget only draws them and opens the app on tap.
 */
class PapoStreakWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val label = widgetData.getString("streak_label", null) ?: "Papo"
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.papo_streak_widget).apply {
                setTextViewText(R.id.streak_label, label)
                setContentDescription(R.id.streak_root, label)
                setOnClickPendingIntent(
                    R.id.streak_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
