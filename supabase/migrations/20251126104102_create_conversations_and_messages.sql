/*
  # Crear tabla conversations y messages

  1. Nueva Tabla conversations
    - Conversaciones del agente IAMAI con clientes
    
  2. Nueva Tabla messages
    - Mensajes individuales de cada conversación

  3. Security - RLS habilitado
  4. Indexes para búsqueda y filtrado
*/

-- Create conversations table
CREATE TABLE IF NOT EXISTS conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  channel text NOT NULL CHECK (channel IN ('whatsapp', 'telegram', 'email', 'app')),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'resolved', 'archived')),
  last_message_at timestamptz DEFAULT now() NOT NULL,
  sentiment text DEFAULT 'neutral' CHECK (sentiment IN ('positive', 'neutral', 'negative')),
  last_intent text,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL
);

-- Create messages table
CREATE TABLE IF NOT EXISTS messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id uuid NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
  sender_type text NOT NULL CHECK (sender_type IN ('client', 'iamai')),
  content text NOT NULL,
  sentiment text DEFAULT 'neutral' CHECK (sentiment IN ('positive', 'neutral', 'negative')),
  intent text,
  metadata jsonb DEFAULT '{}'::jsonb,
  sent_at timestamptz DEFAULT now() NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL
);

-- Create indexes
CREATE INDEX IF NOT EXISTS conversations_client_idx ON conversations(client_id);
CREATE INDEX IF NOT EXISTS conversations_channel_idx ON conversations(channel);
CREATE INDEX IF NOT EXISTS conversations_sentiment_idx ON conversations(sentiment);
CREATE INDEX IF NOT EXISTS conversations_last_message_idx ON conversations(last_message_at DESC);
CREATE INDEX IF NOT EXISTS messages_conversation_idx ON messages(conversation_id);
CREATE INDEX IF NOT EXISTS messages_sent_at_idx ON messages(sent_at DESC);

-- Enable RLS
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;

-- Policies for conversations
CREATE POLICY "Authenticated users can read conversations"
  ON conversations FOR SELECT TO authenticated USING (true);

CREATE POLICY "Admins can manage conversations"
  ON conversations FOR ALL TO authenticated
  USING (EXISTS (SELECT 1 FROM workers WHERE workers.id = auth.uid() AND workers.role = 'admin'))
  WITH CHECK (EXISTS (SELECT 1 FROM workers WHERE workers.id = auth.uid() AND workers.role = 'admin'));

-- Policies for messages  
CREATE POLICY "Authenticated users can read messages"
  ON messages FOR SELECT TO authenticated USING (true);

CREATE POLICY "Admins can manage messages"
  ON messages FOR ALL TO authenticated
  USING (EXISTS (SELECT 1 FROM workers WHERE workers.id = auth.uid() AND workers.role = 'admin'))
  WITH CHECK (EXISTS (SELECT 1 FROM workers WHERE workers.id = auth.uid() AND workers.role = 'admin'));
