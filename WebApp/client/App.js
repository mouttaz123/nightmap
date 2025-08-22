import React, { useEffect, useState } from 'react';
import { StyleSheet, Text, View, FlatList, Linking } from 'react-native';
import * as Location from 'expo-location';


const API = 'http://127.0.0.1:8000';


export default function App() {
    const [events, setEvents] = useState([]);
    const [errorMsg, setErrorMsg] = useState(null);


    useEffect(() => {
        (async () => {
            let { status } = await Location.requestForegroundPermissionsAsync();
            if (status !== 'granted') {
                setErrorMsg('Permission to access location was denied');
                return;
            }


            let loc = await Location.getCurrentPositionAsync({});
            const lat = loc.coords.latitude;
            const lon = loc.coords.longitude;
            const res = await fetch(`${API}/events/now?lat=${lat}&lon=${lon}&radius_km=15&hours_ahead=6`);
            const data = await res.json();
            setEvents(data);
        })();
    }, []);


    return (
        <View style={styles.container}>
            <Text style={styles.title}>Happening Now</Text>
            {errorMsg && <Text>{errorMsg}</Text>}
            <FlatList
                data={events}
                keyExtractor={(item) => item.id}
                renderItem={({ item }) => (
                    <View style={styles.card}>
                        <Text style={styles.name}>{item.title}</Text>
                        <Text style={styles.venue}>{item.venue.name}</Text>
                        <Text>{new Date(item.start_time).toLocaleTimeString()} - {new Date(item.end_time).toLocaleTimeString()}</Text>
                        {item.ticket_link && (
                            <Text style={styles.link} onPress={() => Linking.openURL(item.ticket_link)}>Tickets</Text>
                        )}
                    </View>
                )}
            />
        </View>
    );
}


const styles = StyleSheet.create({
    container: { flex: 1, paddingTop: 60, paddingHorizontal: 16 },
    title: { fontSize: 28, fontWeight: '800', marginBottom: 16 },
    card: { padding: 12, borderWidth: 1, borderRadius: 10, marginBottom: 10 },
    name: { fontSize: 18, fontWeight: '700' },
    venue: { fontSize: 16, opacity: 0.8 },
    link: { color: 'blue', marginTop: 6 }
});