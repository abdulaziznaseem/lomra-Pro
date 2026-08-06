/**
 * Lomra database types.
 *
 * This file mirrors the output of:
 *   npm run db:types
 * (`supabase gen types typescript`). Do not hand-edit it — change the migration
 * and regenerate. It is checked in so the app typechecks without a database.
 *
 * Note: PostGIS `geography` columns come through as `unknown`, which is what the
 * generator emits. Use the helpers in `src/lib/geo.ts` to read and write them.
 */

export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[];

export type Database = {
  public: {
    Tables: {
      blocks: {
        Row: {
          blocked_id: string;
          blocker_id: string;
          created_at: string;
          id: string;
        };
        Insert: {
          blocked_id: string;
          blocker_id: string;
          created_at?: string;
          id?: string;
        };
        Update: {
          blocked_id?: string;
          blocker_id?: string;
          created_at?: string;
          id?: string;
        };
        Relationships: [];
      };
      books: {
        Row: {
          author: string | null;
          cover_url: string | null;
          created_at: string;
          created_by: string | null;
          id: string;
          isbn: string | null;
          open_library_id: string | null;
          published_year: number | null;
          publisher: string | null;
          source: Database["public"]["Enums"]["book_source"];
          title: string;
          updated_at: string;
        };
        Insert: {
          author?: string | null;
          cover_url?: string | null;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          isbn?: string | null;
          open_library_id?: string | null;
          published_year?: number | null;
          publisher?: string | null;
          source?: Database["public"]["Enums"]["book_source"];
          title: string;
          updated_at?: string;
        };
        Update: {
          author?: string | null;
          cover_url?: string | null;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          isbn?: string | null;
          open_library_id?: string | null;
          published_year?: number | null;
          publisher?: string | null;
          source?: Database["public"]["Enums"]["book_source"];
          title?: string;
          updated_at?: string;
        };
        Relationships: [];
      };
      conversations: {
        Row: {
          buyer_id: string;
          created_at: string;
          id: string;
          last_message_at: string | null;
          listing_id: string;
          seller_id: string;
          state: Database["public"]["Enums"]["conversation_state"];
        };
        Insert: {
          buyer_id: string;
          created_at?: string;
          id?: string;
          last_message_at?: string | null;
          listing_id: string;
          seller_id: string;
          state?: Database["public"]["Enums"]["conversation_state"];
        };
        Update: {
          buyer_id?: string;
          created_at?: string;
          id?: string;
          last_message_at?: string | null;
          listing_id?: string;
          seller_id?: string;
          state?: Database["public"]["Enums"]["conversation_state"];
        };
        Relationships: [
          {
            foreignKeyName: "conversations_listing_id_fkey";
            columns: ["listing_id"];
            isOneToOne: false;
            referencedRelation: "listings";
            referencedColumns: ["id"];
          },
        ];
      };
      discovery_events: {
        Row: {
          action: Database["public"]["Enums"]["discovery_action"];
          bucket: Database["public"]["Enums"]["discovery_bucket"];
          created_at: string;
          id: string;
          listing_id: string;
          user_id: string;
        };
        Insert: {
          action: Database["public"]["Enums"]["discovery_action"];
          bucket: Database["public"]["Enums"]["discovery_bucket"];
          created_at?: string;
          id?: string;
          listing_id: string;
          user_id: string;
        };
        Update: {
          action?: Database["public"]["Enums"]["discovery_action"];
          bucket?: Database["public"]["Enums"]["discovery_bucket"];
          created_at?: string;
          id?: string;
          listing_id?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "discovery_events_listing_id_fkey";
            columns: ["listing_id"];
            isOneToOne: false;
            referencedRelation: "listings";
            referencedColumns: ["id"];
          },
        ];
      };
      follows: {
        Row: {
          created_at: string;
          follower_id: string;
          id: string;
          target_id: string;
          target_type: Database["public"]["Enums"]["follow_target_type"];
        };
        Insert: {
          created_at?: string;
          follower_id: string;
          id?: string;
          target_id: string;
          target_type: Database["public"]["Enums"]["follow_target_type"];
        };
        Update: {
          created_at?: string;
          follower_id?: string;
          id?: string;
          target_id?: string;
          target_type?: Database["public"]["Enums"]["follow_target_type"];
        };
        Relationships: [];
      };
      listing_photos: {
        Row: {
          id: string;
          listing_id: string;
          position: number;
          url: string;
        };
        Insert: {
          id?: string;
          listing_id: string;
          position?: number;
          url: string;
        };
        Update: {
          id?: string;
          listing_id?: string;
          position?: number;
          url?: string;
        };
        Relationships: [
          {
            foreignKeyName: "listing_photos_listing_id_fkey";
            columns: ["listing_id"];
            isOneToOne: false;
            referencedRelation: "listings";
            referencedColumns: ["id"];
          },
        ];
      };
      listings: {
        Row: {
          book_id: string;
          condition: Database["public"]["Enums"]["listing_condition"] | null;
          created_at: string;
          currency: string;
          description: string | null;
          id: string;
          lending_interest: boolean;
          location: unknown | null;
          price: number | null;
          seller_id: string;
          shelf_item_id: string;
          status: Database["public"]["Enums"]["listing_status"];
          type: Database["public"]["Enums"]["listing_type"];
          updated_at: string;
        };
        Insert: {
          book_id: string;
          condition?: Database["public"]["Enums"]["listing_condition"] | null;
          created_at?: string;
          currency?: string;
          description?: string | null;
          id?: string;
          lending_interest?: boolean;
          location?: unknown | null;
          price?: number | null;
          seller_id: string;
          shelf_item_id: string;
          status?: Database["public"]["Enums"]["listing_status"];
          type?: Database["public"]["Enums"]["listing_type"];
          updated_at?: string;
        };
        Update: {
          book_id?: string;
          condition?: Database["public"]["Enums"]["listing_condition"] | null;
          created_at?: string;
          currency?: string;
          description?: string | null;
          id?: string;
          lending_interest?: boolean;
          location?: unknown | null;
          price?: number | null;
          seller_id?: string;
          shelf_item_id?: string;
          status?: Database["public"]["Enums"]["listing_status"];
          type?: Database["public"]["Enums"]["listing_type"];
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "listings_book_id_fkey";
            columns: ["book_id"];
            isOneToOne: false;
            referencedRelation: "books";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "listings_shelf_item_id_fkey";
            columns: ["shelf_item_id"];
            isOneToOne: false;
            referencedRelation: "shelf_items";
            referencedColumns: ["id"];
          },
        ];
      };
      messages: {
        Row: {
          body: string;
          conversation_id: string;
          created_at: string;
          id: string;
          read_at: string | null;
          sender_id: string;
        };
        Insert: {
          body: string;
          conversation_id: string;
          created_at?: string;
          id?: string;
          read_at?: string | null;
          sender_id: string;
        };
        Update: {
          body?: string;
          conversation_id?: string;
          created_at?: string;
          id?: string;
          read_at?: string | null;
          sender_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "messages_conversation_id_fkey";
            columns: ["conversation_id"];
            isOneToOne: false;
            referencedRelation: "conversations";
            referencedColumns: ["id"];
          },
        ];
      };
      profiles: {
        Row: {
          avatar_url: string | null;
          bio: string | null;
          created_at: string;
          display_name: string | null;
          id: string;
          location: unknown | null;
          neighbourhood: string | null;
          updated_at: string;
          username: string;
        };
        Insert: {
          avatar_url?: string | null;
          bio?: string | null;
          created_at?: string;
          display_name?: string | null;
          id: string;
          location?: unknown | null;
          neighbourhood?: string | null;
          updated_at?: string;
          username: string;
        };
        Update: {
          avatar_url?: string | null;
          bio?: string | null;
          created_at?: string;
          display_name?: string | null;
          id?: string;
          location?: unknown | null;
          neighbourhood?: string | null;
          updated_at?: string;
          username?: string;
        };
        Relationships: [];
      };
      reports: {
        Row: {
          created_at: string;
          id: string;
          note: string | null;
          reason: Database["public"]["Enums"]["report_reason"];
          reporter_id: string;
          subject_id: string;
          subject_type: Database["public"]["Enums"]["report_subject_type"];
        };
        Insert: {
          created_at?: string;
          id?: string;
          note?: string | null;
          reason: Database["public"]["Enums"]["report_reason"];
          reporter_id: string;
          subject_id: string;
          subject_type: Database["public"]["Enums"]["report_subject_type"];
        };
        Update: {
          created_at?: string;
          id?: string;
          note?: string | null;
          reason?: Database["public"]["Enums"]["report_reason"];
          reporter_id?: string;
          subject_id?: string;
          subject_type?: Database["public"]["Enums"]["report_subject_type"];
        };
        Relationships: [];
      };
      reviews: {
        Row: {
          body: string | null;
          created_at: string;
          id: string;
          rating: number;
          subject_id: string;
          subject_type: Database["public"]["Enums"]["review_subject_type"];
          updated_at: string;
          user_id: string;
        };
        Insert: {
          body?: string | null;
          created_at?: string;
          id?: string;
          rating: number;
          subject_id: string;
          subject_type: Database["public"]["Enums"]["review_subject_type"];
          updated_at?: string;
          user_id: string;
        };
        Update: {
          body?: string | null;
          created_at?: string;
          id?: string;
          rating?: number;
          subject_id?: string;
          subject_type?: Database["public"]["Enums"]["review_subject_type"];
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [];
      };
      shelf_items: {
        Row: {
          book_id: string;
          created_at: string;
          id: string;
          status: Database["public"]["Enums"]["shelf_item_status"];
          updated_at: string;
          user_id: string;
        };
        Insert: {
          book_id: string;
          created_at?: string;
          id?: string;
          status?: Database["public"]["Enums"]["shelf_item_status"];
          updated_at?: string;
          user_id: string;
        };
        Update: {
          book_id?: string;
          created_at?: string;
          id?: string;
          status?: Database["public"]["Enums"]["shelf_item_status"];
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "shelf_items_book_id_fkey";
            columns: ["book_id"];
            isOneToOne: false;
            referencedRelation: "books";
            referencedColumns: ["id"];
          },
        ];
      };
      wanted_posts: {
        Row: {
          book_id: string;
          created_at: string;
          id: string;
          location: unknown | null;
          note: string | null;
          status: Database["public"]["Enums"]["wanted_post_status"];
          updated_at: string;
          user_id: string;
        };
        Insert: {
          book_id: string;
          created_at?: string;
          id?: string;
          location?: unknown | null;
          note?: string | null;
          status?: Database["public"]["Enums"]["wanted_post_status"];
          updated_at?: string;
          user_id: string;
        };
        Update: {
          book_id?: string;
          created_at?: string;
          id?: string;
          location?: unknown | null;
          note?: string | null;
          status?: Database["public"]["Enums"]["wanted_post_status"];
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "wanted_posts_book_id_fkey";
            columns: ["book_id"];
            isOneToOne: false;
            referencedRelation: "books";
            referencedColumns: ["id"];
          },
        ];
      };
    };
    Views: Record<never, never>;
    Functions: {
      listings_near: {
        Args: {
          in_lat: number;
          in_lng: number;
          in_radius_km?: number;
          in_limit?: number;
          in_offset?: number;
        };
        Returns: {
          listing_id: string;
          book_id: string;
          seller_id: string;
          price: number | null;
          currency: string;
          condition: Database["public"]["Enums"]["listing_condition"] | null;
          created_at: string;
          distance_km: number;
        }[];
      };
    };
    Enums: {
      book_source: "open_library" | "user_created";
      conversation_state: "active" | "archived" | "closed";
      discovery_action: "impression" | "tap";
      discovery_bucket: "personalised" | "popular" | "wildcard";
      follow_target_type: "user" | "book";
      listing_condition:
        | "new"
        | "like_new"
        | "very_good"
        | "good"
        | "acceptable";
      listing_status: "active" | "sold" | "withdrawn";
      listing_type: "sale" | "lend";
      report_reason:
        | "spam"
        | "scam"
        | "inappropriate"
        | "counterfeit"
        | "harassment"
        | "wrong_book"
        | "other";
      report_subject_type:
        | "user"
        | "listing"
        | "book"
        | "message"
        | "wanted_post"
        | "review";
      review_subject_type: "book" | "seller";
      shelf_item_status: "owned" | "for_sale";
      wanted_post_status: "active" | "fulfilled" | "withdrawn";
    };
    CompositeTypes: Record<never, never>;
  };
};

type PublicSchema = Database["public"];

export type Tables<T extends keyof PublicSchema["Tables"]> =
  PublicSchema["Tables"][T]["Row"];

export type TablesInsert<T extends keyof PublicSchema["Tables"]> =
  PublicSchema["Tables"][T]["Insert"];

export type TablesUpdate<T extends keyof PublicSchema["Tables"]> =
  PublicSchema["Tables"][T]["Update"];

export type Enums<T extends keyof PublicSchema["Enums"]> =
  PublicSchema["Enums"][T];

export type FunctionReturns<T extends keyof PublicSchema["Functions"]> =
  PublicSchema["Functions"][T]["Returns"];
