-- Location: supabase/migrations/20250821233924_friends_management_with_auth.sql
-- Schema Analysis: Fresh project - creating complete friends management system
-- Integration Type: New module with authentication
-- Dependencies: None (fresh schema)

-- 1. Create custom types
CREATE TYPE public.friend_request_status AS ENUM ('pending', 'accepted', 'declined', 'blocked');
CREATE TYPE public.location_sharing_status AS ENUM ('active', 'paused', 'stopped');
CREATE TYPE public.user_role AS ENUM ('admin', 'member');

-- 2. Core user profiles table (intermediary for PostgREST compatibility)
CREATE TABLE public.user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    display_name TEXT,
    bio TEXT,
    avatar_url TEXT,
    role public.user_role DEFAULT 'member'::public.user_role,
    is_active BOOLEAN DEFAULT true,
    privacy_location_sharing BOOLEAN DEFAULT true,
    privacy_show_online_status BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. Friends/connections table
CREATE TABLE public.friendships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    requester_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    addressee_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    status public.friend_request_status DEFAULT 'pending'::public.friend_request_status,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT no_self_friendship CHECK (requester_id != addressee_id)
);

-- 4. User live locations table
CREATE TABLE public.user_locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    accuracy DECIMAL(8, 2),
    heading DECIMAL(5, 2),
    speed DECIMAL(6, 2),
    address TEXT,
    sharing_status public.location_sharing_status DEFAULT 'active'::public.location_sharing_status,
    expires_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 5. Location sharing permissions table
CREATE TABLE public.location_shares (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sharer_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    viewer_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    permission_granted BOOLEAN DEFAULT false,
    expires_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT no_self_location_share CHECK (sharer_id != viewer_id)
);

-- 6. Create essential indexes
CREATE INDEX idx_user_profiles_email ON public.user_profiles(email);
CREATE INDEX idx_user_profiles_display_name ON public.user_profiles(display_name);
CREATE INDEX idx_friendships_requester ON public.friendships(requester_id);
CREATE INDEX idx_friendships_addressee ON public.friendships(addressee_id);
CREATE INDEX idx_friendships_status ON public.friendships(status);
CREATE INDEX idx_user_locations_user_id ON public.user_locations(user_id);
CREATE INDEX idx_user_locations_updated_at ON public.user_locations(updated_at);
CREATE INDEX idx_location_shares_sharer ON public.location_shares(sharer_id);
CREATE INDEX idx_location_shares_viewer ON public.location_shares(viewer_id);

-- Prevent duplicate friendship requests
CREATE UNIQUE INDEX idx_unique_friendship 
ON public.friendships (LEAST(requester_id, addressee_id), GREATEST(requester_id, addressee_id))
WHERE status IN ('pending', 'accepted');

-- 7. Enable RLS for all tables
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.friendships ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.location_shares ENABLE ROW LEVEL SECURITY;

-- 8. Helper functions (created before RLS policies)
CREATE OR REPLACE FUNCTION public.are_friends(user1_id UUID, user2_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.friendships f
    WHERE f.status = 'accepted'
    AND (
        (f.requester_id = user1_id AND f.addressee_id = user2_id) OR
        (f.requester_id = user2_id AND f.addressee_id = user1_id)
    )
)
$$;

CREATE OR REPLACE FUNCTION public.can_view_location(sharer_uuid UUID, viewer_uuid UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.location_shares ls
    JOIN public.user_profiles up ON ls.sharer_id = up.id
    WHERE ls.sharer_id = sharer_uuid 
    AND ls.viewer_id = viewer_uuid
    AND ls.permission_granted = true
    AND up.privacy_location_sharing = true
    AND (ls.expires_at IS NULL OR ls.expires_at > CURRENT_TIMESTAMP)
)
$$;

-- 9. RLS Policies using correct patterns
-- Pattern 1: Core user table (user_profiles) - Simple only, no functions
CREATE POLICY "users_manage_own_user_profiles"
ON public.user_profiles
FOR ALL
TO authenticated
USING (id = auth.uid())
WITH CHECK (id = auth.uid());

-- Pattern 2: Simple user ownership for friendships
CREATE POLICY "users_manage_own_friendships"
ON public.friendships
FOR ALL
TO authenticated
USING (requester_id = auth.uid() OR addressee_id = auth.uid())
WITH CHECK (requester_id = auth.uid());

-- Pattern 2: Simple user ownership for user_locations
CREATE POLICY "users_manage_own_locations"
ON public.user_locations
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Pattern 7: Complex relationships for location_shares
CREATE POLICY "users_manage_location_shares"
ON public.location_shares
FOR ALL
TO authenticated
USING (sharer_id = auth.uid() OR viewer_id = auth.uid())
WITH CHECK (sharer_id = auth.uid());

-- Friends can view shared locations
CREATE POLICY "friends_view_shared_locations"
ON public.user_locations
FOR SELECT
TO authenticated
USING (public.can_view_location(user_id, auth.uid()));

-- 10. Automatic profile creation trigger function
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.user_profiles (id, email, full_name, display_name)
    VALUES (
        NEW.id, 
        NEW.email, 
        COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
        COALESCE(NEW.raw_user_meta_data->>'display_name', split_part(NEW.email, '@', 1))
    );
    RETURN NEW;
END;
$$;

-- Create trigger for new user creation
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 11. Utility functions for friend management
CREATE OR REPLACE FUNCTION public.send_friend_request(target_user_id UUID)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    request_id UUID;
BEGIN
    -- Check if users are not already friends or have pending request
    IF EXISTS (
        SELECT 1 FROM public.friendships
        WHERE (requester_id = auth.uid() AND addressee_id = target_user_id)
           OR (requester_id = target_user_id AND addressee_id = auth.uid())
    ) THEN
        RAISE EXCEPTION 'Friendship already exists or request pending';
    END IF;
    
    -- Create friend request
    INSERT INTO public.friendships (requester_id, addressee_id, status)
    VALUES (auth.uid(), target_user_id, 'pending')
    RETURNING id INTO request_id;
    
    RETURN request_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.accept_friend_request(request_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    -- Update friendship status and create reciprocal location sharing
    UPDATE public.friendships
    SET status = 'accepted', updated_at = CURRENT_TIMESTAMP
    WHERE id = request_id AND addressee_id = auth.uid();
    
    -- Auto-create location sharing permissions for both users
    INSERT INTO public.location_shares (sharer_id, viewer_id, permission_granted)
    SELECT requester_id, addressee_id, true FROM public.friendships WHERE id = request_id
    ON CONFLICT DO NOTHING;
    
    INSERT INTO public.location_shares (sharer_id, viewer_id, permission_granted)
    SELECT addressee_id, requester_id, true FROM public.friendships WHERE id = request_id
    ON CONFLICT DO NOTHING;
    
    RETURN FOUND;
END;
$$;

-- 12. Location update function
CREATE OR REPLACE FUNCTION public.update_user_location(
    lat DECIMAL(10, 8),
    lng DECIMAL(11, 8),
    acc DECIMAL(8, 2) DEFAULT NULL,
    addr TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    location_id UUID;
BEGIN
    -- Upsert user location
    INSERT INTO public.user_locations (user_id, latitude, longitude, accuracy, address, updated_at)
    VALUES (auth.uid(), lat, lng, acc, addr, CURRENT_TIMESTAMP)
    ON CONFLICT (user_id) 
    DO UPDATE SET 
        latitude = EXCLUDED.latitude,
        longitude = EXCLUDED.longitude,
        accuracy = EXCLUDED.accuracy,
        address = EXCLUDED.address,
        updated_at = EXCLUDED.updated_at
    RETURNING id INTO location_id;
    
    RETURN location_id;
END;
$$;

-- 13. Complete Mock Data with Auth Users
DO $$
DECLARE
    admin_uuid UUID := gen_random_uuid();
    user1_uuid UUID := gen_random_uuid();
    user2_uuid UUID := gen_random_uuid();
    user3_uuid UUID := gen_random_uuid();
    friendship1_id UUID;
    friendship2_id UUID;
BEGIN
    -- Create complete auth users with all required fields
    INSERT INTO auth.users (
        id, instance_id, aud, role, email, encrypted_password, email_confirmed_at,
        created_at, updated_at, raw_user_meta_data, raw_app_meta_data,
        is_sso_user, is_anonymous, confirmation_token, confirmation_sent_at,
        recovery_token, recovery_sent_at, email_change_token_new, email_change,
        email_change_sent_at, email_change_token_current, email_change_confirm_status,
        reauthentication_token, reauthentication_sent_at, phone, phone_change,
        phone_change_token, phone_change_sent_at
    ) VALUES
        (admin_uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'admin@nightmap.com', crypt('admin123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Admin User", "display_name": "Admin"}'::jsonb, 
         '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null),
        (user1_uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'sarah@nightmap.com', crypt('password123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Sarah Johnson", "display_name": "Sarah"}'::jsonb, 
         '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null),
        (user2_uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'mike@nightmap.com', crypt('password123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Mike Chen", "display_name": "Mike"}'::jsonb, 
         '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null),
        (user3_uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'emma@nightmap.com', crypt('password123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Emma Davis", "display_name": "Emma"}'::jsonb, 
         '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null);

    -- Create user profiles (will be auto-created by trigger, but adding bio and avatar)
    UPDATE public.user_profiles SET 
        bio = 'Platform administrator',
        role = 'admin',
        avatar_url = 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face'
    WHERE id = admin_uuid;

    UPDATE public.user_profiles SET 
        bio = 'Love exploring nightlife and meeting new people!',
        avatar_url = 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150&h=150&fit=crop&crop=face'
    WHERE id = user1_uuid;

    UPDATE public.user_profiles SET 
        bio = 'Always down for a good party 🎉',
        avatar_url = 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face'
    WHERE id = user2_uuid;

    UPDATE public.user_profiles SET 
        bio = 'Music lover and event enthusiast',
        avatar_url = 'https://images.unsplash.com/photo-1544725176-7c40e5a71c5e?w=150&h=150&fit=crop&crop=face'
    WHERE id = user3_uuid;

    -- Create friendships
    INSERT INTO public.friendships (requester_id, addressee_id, status)
    VALUES
        (user1_uuid, user2_uuid, 'accepted'),
        (user1_uuid, user3_uuid, 'pending'),
        (user2_uuid, user3_uuid, 'accepted')
    RETURNING id INTO friendship1_id;

    -- Create location shares for accepted friendships
    INSERT INTO public.location_shares (sharer_id, viewer_id, permission_granted)
    VALUES
        (user1_uuid, user2_uuid, true),
        (user2_uuid, user1_uuid, true),
        (user2_uuid, user3_uuid, true),
        (user3_uuid, user2_uuid, true);

    -- Create sample locations
    INSERT INTO public.user_locations (user_id, latitude, longitude, address, sharing_status)
    VALUES
        (user1_uuid, 40.7589, -73.9851, 'Times Square, New York, NY', 'active'),
        (user2_uuid, 40.7505, -73.9934, 'Brooklyn Bridge, New York, NY', 'active'),
        (user3_uuid, 40.7614, -73.9776, 'Central Park, New York, NY', 'paused');

EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'Foreign key error: %', SQLERRM;
    WHEN unique_violation THEN
        RAISE NOTICE 'Unique constraint error: %', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE 'Unexpected error: %', SQLERRM;
END $$;

-- 14. Cleanup function for testing
CREATE OR REPLACE FUNCTION public.cleanup_friends_test_data()
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    auth_user_ids_to_delete UUID[];
BEGIN
    -- Get auth user IDs to delete
    SELECT ARRAY_AGG(id) INTO auth_user_ids_to_delete
    FROM auth.users
    WHERE email LIKE '%@nightmap.com';

    -- Delete in dependency order
    DELETE FROM public.location_shares WHERE sharer_id = ANY(auth_user_ids_to_delete);
    DELETE FROM public.user_locations WHERE user_id = ANY(auth_user_ids_to_delete);
    DELETE FROM public.friendships WHERE requester_id = ANY(auth_user_ids_to_delete) OR addressee_id = ANY(auth_user_ids_to_delete);
    DELETE FROM public.user_profiles WHERE id = ANY(auth_user_ids_to_delete);
    DELETE FROM auth.users WHERE id = ANY(auth_user_ids_to_delete);
EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'Foreign key constraint prevents deletion: %', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE 'Cleanup failed: %', SQLERRM;
END $$;