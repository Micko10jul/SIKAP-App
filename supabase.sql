-- SIKAP (Sistem Informasi Aman Pembiayaan) Database Schema
-- Supabase PostgreSQL Script

-- 1. Create profiles table
CREATE TABLE public.profiles (
  id uuid NOT NULL,
  full_name text,
  avatar_url text,
  updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()),
  CONSTRAINT profiles_pkey PRIMARY KEY (id),
  CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE
);

-- Enable Row Level Security
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- 2. Create cicilan table
CREATE TABLE public.cicilan (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  nama_barang text NOT NULL,
  kategori text NOT NULL,
  harga_pokok numeric NOT NULL DEFAULT 0,
  tenor_bulan integer NOT NULL DEFAULT 1,
  bunga_harian_persen numeric NOT NULL DEFAULT 0,
  gaji_tetap numeric NOT NULL DEFAULT 0,
  tanggal_mulai timestamp with time zone NOT NULL,
  tanggal_selesai timestamp with time zone NOT NULL,
  status text NOT NULL DEFAULT 'Aktif',
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()),
  CONSTRAINT cicilan_pkey PRIMARY KEY (id),
  CONSTRAINT cicilan_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE
);

ALTER TABLE public.cicilan ENABLE ROW LEVEL SECURITY;

-- 3. Create pembayaran_cicilan table
CREATE TABLE public.pembayaran_cicilan (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  cicilan_id uuid NOT NULL,
  user_id uuid NOT NULL,
  bulan_ke integer NOT NULL,
  nominal_bayar numeric NOT NULL DEFAULT 0,
  jatuh_tempo timestamp with time zone NOT NULL,
  status text NOT NULL DEFAULT 'Belum Lunas',
  tanggal_bayar_asli timestamp with time zone,
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()),
  CONSTRAINT pembayaran_cicilan_pkey PRIMARY KEY (id),
  CONSTRAINT pembayaran_cicilan_cicilan_id_fkey FOREIGN KEY (cicilan_id) REFERENCES public.cicilan(id) ON DELETE CASCADE,
  CONSTRAINT pembayaran_cicilan_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE
);

ALTER TABLE public.pembayaran_cicilan ENABLE ROW LEVEL SECURITY;

-- 4. Create notifications table
CREATE TABLE public.notifications (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  title text NOT NULL,
  message text NOT NULL,
  category text,
  type text,
  is_read boolean NOT NULL DEFAULT false,
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()),
  CONSTRAINT notifications_pkey PRIMARY KEY (id),
  CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE
);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- 5. Trigger to automatically create a profile entry on user sign up
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, avatar_url)
  VALUES (
    new.id,
    COALESCE(new.raw_user_meta_data->>'full_name', 'Micko'),
    NULL
  );
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 6. Setup policies (Sample permissive policies for development)
CREATE POLICY "Users can manage their own profile" ON public.profiles 
  FOR ALL USING (auth.uid() = id);

CREATE POLICY "Users can manage their own cicilan" ON public.cicilan 
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can manage their own pembayaran" ON public.pembayaran_cicilan 
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can manage their own notifications" ON public.notifications 
  FOR ALL USING (auth.uid() = user_id);