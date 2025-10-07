//
//  TodayNewsWidget.swift
//  TodayNewsWidget
//
//  Created by Carlos Rivas on 06/10/25.
//

import WidgetKit
import SwiftUI
// import UIKit // <--- ELIMINADO: Ya no es necesario si no usas UIImage directamente
import CoreText // Necesario para CTFontManagerRegisterFontsForURL, aunque es un framework C/C++


struct Provider: TimelineProvider {

    func placeholder(in context: Context) -> NewsArticleEntry {
      NewsArticleEntry(date: Date(), title: "Título de prueba", description: "Descripción de prueba", imageName: "placeholder_image",  displaySize: context.displaySize) // CAMBIO: Usar imageName
    }

    func getSnapshot(in context: Context, completion: @escaping (NewsArticleEntry) -> ()) {
      let entry: NewsArticleEntry
      if context.isPreview{
        entry = placeholder(in: context)
      }
      else{
        let userDefaults = UserDefaults(suiteName: "group.com.carlosrivas.adaptiveApp")
        let title = userDefaults?.string(forKey: "headline_title") ?? "No Title Set"
        let description = userDefaults?.string(forKey: "headline_description") ?? "No Description Set"
        // CAMBIO: Asumimos que "filename" ahora guarda el nombre de la imagen en Assets.xcassets
        let imageName = userDefaults?.string(forKey: "filename") ?? "default_widget_image" // CAMBIO: Usar imageName, con un valor por defecto que exista en tus Assets.xcassets
        
        entry = NewsArticleEntry(date: Date(), title: title, description: description, imageName: imageName, displaySize: context.displaySize) // CAMBIO: Usar imageName
      }
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
      getSnapshot(in: context) { (entry) in
        let timeline = Timeline(entries: [entry], policy: .atEnd)
                  completion(timeline)
              }
    }
}

// The date and any data you want to pass into your app must conform to TimelineEntry
struct NewsArticleEntry: TimelineEntry {
    let date: Date
    let title: String
    let description:String
    let imageName: String // CAMBIO: filename ahora es imageName
    let displaySize: CGSize
}

//View that holds the contents of the widget
struct NewsWidgetsEntryView : View {
    
    var entry: Provider.Entry
    var bundle: URL {
           let bundle = Bundle.main
           if bundle.bundleURL.pathExtension == "appex" {
               // Peel off two directory levels - MY_APP.app/PlugIns/MY_APP_EXTENSION.appex
               var url = bundle.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
               url.append(component: "Frameworks/App.framework/flutter_assets")
               return url
           }
           return bundle.bundleURL
       }

    // CAMBIO: ChartImage ahora usa SwiftUI.Image directamente con el nombre de la imagen
    var ChartImage: some View {
        // Asumimos que entry.imageName es el nombre de una imagen en tu Asset Catalog
        Image(entry.imageName)
            .resizable()
            .scaledToFit() // Más robusto que aspectRatio(contentMode: .fit) en algunos casos, o usa lo que prefieras
            .frame(width: entry.displaySize.height * 0.5, height: entry.displaySize.height * 0.5, alignment: .center)
            // .background(Color.gray) // Puedes añadir un background para depuración si la imagen no se ve
    }
    
    init(entry: Provider.Entry){
     self.entry = entry
     // Esto puede fallar si la fuente no está en el bundle. Considerar manejo de errores.
     // NOTA: CTFontManagerRegisterFontsForURL es de CoreText (C/C++), no de UIKit, por eso se mantiene.
     CTFontManagerRegisterFontsForURL(bundle.appending(path: "/fonts/Chewy-Regular.ttf") as CFURL, CTFontManagerScope.process, nil)
    }

    var body: some View {
      VStack {
            Text(entry.title).font(Font.custom("Chewy", size: 13))
            Text(entry.description).font(.system(size: 12)).padding(10)
            ChartImage
        }
    }
}


struct TodayNewsWidget: Widget {
    let kind: String = "TodayNewsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                NewsWidgetsEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                NewsWidgetsEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("Mi Widget")
        .description("Este es un widget de ejemplo.")
    }
}

#Preview(as: .systemSmall) {
    TodayNewsWidget()
} timeline: {
    // CAMBIO: Usamos imageName para el preview
    NewsArticleEntry(date: .now, title: "Título de Previsualización 1", description: "Una descripción para la previsualización del widget.", imageName: "preview_image_1", displaySize: CGSize(width: 150, height: 150)) // CAMBIO: Asegúrate de tener una imagen llamada "preview_image_1" en tus Assets
    NewsArticleEntry(date: .now, title: "Título de Previsualización 2", description: "Otra descripción de previsualización.", imageName: "preview_image_2", displaySize: CGSize(width: 150, height: 150)) // CAMBIO: Asegúrate de tener una imagen llamada "preview_image_2" en tus Assets
}