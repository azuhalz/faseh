//
//  SupabaseClient.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 15/12/26.
//

import Foundation
import Supabase

enum SupabaseClientProvider {
    static let shared: SupabaseClient = {
        guard
            let urlString = Bundle.main.object(
                forInfoDictionaryKey: "SUPABASE_URL"
            ) as? String,
            let key = Bundle.main.object(
                forInfoDictionaryKey: "SUPABASE_PUBLISHABLE_KEY"
            ) as? String,
            let url = URL(string: urlString)
        else {
            fatalError("Supabase configuration is missing.")
        }

        return SupabaseClient(
            supabaseURL: url,
            supabaseKey: key
        )
    }()
}
