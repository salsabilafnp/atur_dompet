package com.salsabilafnp.atur_dompet

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class DompetWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { id ->
            val views = RemoteViews(context.packageName, R.layout.dompet_widget).apply {
                setTextViewText(R.id.main, widgetData.getString("main", null) ?: "Rp -")
                setTextViewText(R.id.savings, widgetData.getString("savings", null) ?: "Rp -")
                setTextViewText(R.id.income, widgetData.getString("income", null) ?: "Rp -")
                setTextViewText(R.id.expense, widgetData.getString("expense", null) ?: "Rp -")
                setOnClickPendingIntent(R.id.root, HomeWidgetLaunchIntent.getActivity(
                    context, MainActivity::class.java))
                setOnClickPendingIntent(R.id.add, HomeWidgetLaunchIntent.getActivity(
                    context, MainActivity::class.java, Uri.parse("aturdompet://add-transaction")))
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
